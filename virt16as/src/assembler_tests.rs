use super::*;
use std::sync::atomic::{AtomicUsize, Ordering};

fn location() -> SourceLocation {
    SourceLocation {
        file: PathBuf::from("test.asm"),
        line: 1,
    }
}

fn temporary_directory() -> PathBuf {
    static NEXT_ID: AtomicUsize = AtomicUsize::new(0);

    let path = std::env::temp_dir().join(format!(
        "virt16as-test-{}-{}",
        std::process::id(),
        NEXT_ID.fetch_add(1, Ordering::Relaxed)
    ));
    std::fs::create_dir_all(&path).unwrap();
    path
}

fn write_source(path: &Path, source: &str) {
    std::fs::create_dir_all(path.parent().unwrap()).unwrap();
    std::fs::write(path, source).unwrap();
}

fn assemble_text(source: &str) -> Result<AssemblyOutput, String> {
    let directory = temporary_directory();
    let path = directory.join("input.asm");
    write_source(&path, source);
    let result = assemble(&path);
    std::fs::remove_dir_all(directory).unwrap();
    result
}

#[test]
fn lexes_words_punctuation_and_comments() {
    let line = lex_line("LOAD R1, #42 ; comment", location()).unwrap();

    assert_eq!(
        line.tokens,
        vec![
            Token::Word("LOAD".into()),
            Token::Word("R1".into()),
            Token::Punctuation(','),
            Token::Word("#42".into()),
        ]
    );
}

#[test]
fn separates_labels_and_array_punctuation() {
    let line = lex_line(".main: .PLACE [1, 2]", location()).unwrap();

    assert_eq!(
        line.tokens,
        vec![
            Token::Word(".main".into()),
            Token::Punctuation(':'),
            Token::Word(".PLACE".into()),
            Token::Punctuation('['),
            Token::Word("1".into()),
            Token::Punctuation(','),
            Token::Word("2".into()),
            Token::Punctuation(']'),
        ]
    );
}

#[test]
fn keeps_comment_characters_inside_quoted_strings() {
    let line = lex_line(".PLACE 0x2900 \"a;b\"", location()).unwrap();

    assert_eq!(
        line.tokens,
        vec![
            Token::Word(".PLACE".into()),
            Token::Word("0x2900".into()),
            Token::Quoted("a;b".into()),
        ]
    );
}

#[test]
fn reports_unterminated_quoted_strings() {
    let error = lex_line("LOAD R1, \"unfinished", location()).unwrap_err();

    assert!(error.contains("test.asm:1"));
    assert!(error.contains("unterminated quoted string"));
}

#[test]
fn loads_nested_imports_relative_to_each_file_and_only_once() {
    let directory = temporary_directory();
    let main = directory.join("main.asm");
    let first = directory.join("lib/first.asm");
    let second = directory.join("lib/second.asm");

    write_source(
        &main,
        "@import \"lib/first.asm\"\n@import \"lib/second.asm\"\nHLT",
    );
    write_source(&first, "NOP\n@import \"second.asm\"");
    write_source(&second, "RET");

    let lines = load_source(&main).unwrap();
    let mnemonics: Vec<&str> = lines
        .iter()
        .map(|line| match &line.tokens[0] {
            Token::Word(word) => word.as_str(),
            _ => panic!("expected instruction token"),
        })
        .collect();

    assert_eq!(mnemonics, ["NOP", "RET", "HLT"]);
    assert_eq!(lines[1].location.file, second.canonicalize().unwrap());

    std::fs::remove_dir_all(directory).unwrap();
}

#[test]
fn reports_import_cycles() {
    let directory = temporary_directory();
    let first = directory.join("first.asm");
    let second = directory.join("second.asm");
    write_source(&first, "@import \"second.asm\"");
    write_source(&second, "@import \"first.asm\"");

    let error = load_source(&first).unwrap_err();

    assert!(error.contains("import cycle"));
    std::fs::remove_dir_all(directory).unwrap();
}

#[test]
fn encodes_load_immediate_and_halt_in_vm_byte_order() {
    let output = assemble_text(".main:\nLOAD R1, #0x1234\nHLT").unwrap();

    assert_eq!(
        output.binary,
        [0x40, 0x00, 0x34, 0x12, 0x00, 0xC8, 0x00, 0x00]
    );
    assert_eq!(output.debug.lines().count(), 2);
}

#[test]
fn resolves_forward_labels_and_places_main_first() {
    let output = assemble_text(".later:\nHLT\n.main:\nJMP .later\nHLT").unwrap();

    assert_eq!(&output.binary[..4], [0x00, 0x78, 0x04, 0x00]);
    assert!(output.data.contains(".main: 0x0000"));
    assert!(output.data.contains(".later: 0x0004"));
}

#[test]
fn expands_definitions_and_macro_arguments() {
    let source = "\
@define VALUE 0x1234
@macro LOAD_IT [reg, value]
LOAD reg, value
@endmacro
.main:
@LOAD_IT R1, #%VALUE
HLT";
    let output = assemble_text(source).unwrap();

    assert_eq!(&output.binary[..4], [0x40, 0x00, 0x34, 0x12]);
    assert_eq!(output.debug.lines().next(), Some("LOAD R1, #0x1234"));
}

#[test]
fn emits_sparse_placed_data_and_resolves_placed_labels() {
    let source = "\
.PLACE 0x0004 [0x1234, .done]
.main:
HLT
.done:
HLT";
    let output = assemble_text(source).unwrap();

    assert_eq!(output.binary.len(), 12);
    assert_eq!(&output.binary[0..4], [0x00, 0xC8, 0x00, 0x00]);
    assert_eq!(&output.binary[8..12], [0x34, 0x12, 0x02, 0x00]);
}

#[test]
fn rejects_invalid_instructions_and_overlapping_data() {
    let invalid = assemble_text(".main:\nBOGUS").unwrap_err();
    assert!(invalid.contains("unknown instruction BOGUS"));

    let overlap = assemble_text(".PLACE 0 [1]\n.main:\nHLT").unwrap_err();
    assert!(overlap.contains("memory overlap"));
}

#[test]
fn encodes_math_extension_and_rejects_immediates() {
    let output = assemble_text(
        ".main:\nMUL R1, R2, R3\nMULH R1, R2, R3\nMULHU R1, R2, R3\n\
         DIV R1, R2, R3\nDIVU R1, R2, R3\nREM R1, R2, R3\nREMU R1, R2, R3\nHLT",
    )
    .unwrap();
    for operation in 0..7u8 {
        let offset = operation as usize * 4;
        assert_eq!(
            &output.binary[offset..offset + 4],
            &[0x44, 0xf8, operation, 0x30]
        );
    }
    let error = assemble_text(".main:\nMUL R1, R2, #3").unwrap_err();
    assert!(error.contains("invalid register #3"));
}
