use std::collections::HashMap;
use std::path::{Path, PathBuf};

#[derive(Debug, Clone, PartialEq, Eq)]
enum Token {
    Word(String),
    Quoted(String),
    Punctuation(char),
}

#[derive(Debug, Clone)]
struct SourceLocation {
    file: PathBuf,
    line: usize,
}

#[derive(Debug, Clone)]
struct SourceLine {
    location: SourceLocation,
    tokens: Vec<Token>,
}

type Definitions = HashMap<String, Vec<Token>>;
type Macros = HashMap<String, MacroDefinition>;

#[derive(Debug, Clone)]
struct MacroDefinition {
    parameters: Vec<String>,
    body: Vec<SourceLine>,
}

#[derive(Debug, Clone)]
struct Program {
    statements: Vec<Statement>,
}

#[derive(Debug, Clone)]
enum Statement {
    Label {
        name: String,
        location: SourceLocation,
    },
    Instruction(Instruction),
    Place(PlacedData),
}

#[derive(Debug, Clone)]
struct Instruction {
    mnemonic: String,
    operands: Vec<Token>,
    location: SourceLocation,
}

#[derive(Debug, Clone)]
struct PlacedData {
    address: u16,
    values: Vec<PlaceValue>,
    location: SourceLocation,
}

#[derive(Debug, Clone)]
enum PlaceValue {
    Word(u16),
    Label(String),
}

#[derive(Debug, Clone)]
struct LaidOutProgram {
    program: Program,
    labels: HashMap<String, u32>,
}

/// Runs the assembler stages and returns the binary image.
pub fn assemble(input_path: &Path) -> Result<Vec<u8>, String> {
    let lines = load_source(input_path)?;
    let lines = preprocess(lines)?;
    let program = parse_program(lines)?;
    let program = layout_program(program)?;
    encode_program(program)
}

/// Reads and tokenizes source files, expanding imports where they appear.
fn load_source(path: &Path) -> Result<Vec<SourceLine>, String> {
    load_file(path, &mut Vec::new())
}

/// Reads one file and recursively loads its imports.
fn load_file(_path: &Path, _active_imports: &mut Vec<PathBuf>) -> Result<Vec<SourceLine>, String> {
    Err("source loading and imports are not implemented yet".into())
}

/// Converts one source line into tokens, preserving its source location.
fn lex_line(text: &str, location: SourceLocation) -> Result<SourceLine, String> {
    let mut chars = text.chars().peekable();
    let mut tokens = Vec::new();

    while let Some(&c) = chars.peek() {
        match c {
            c if c.is_whitespace() => {
                chars.next();
            }
            ';' => break,
            ',' | '[' | ']' | ':' => {
                chars.next();
                tokens.push(Token::Punctuation(c));
            }
            '"' => {
                chars.next();
                let mut value = String::new();
                let mut closed = false;

                for c in chars.by_ref() {
                    if c == '"' {
                        closed = true;
                        break;
                    }
                    value.push(c);
                }

                if !closed {
                    return Err(format!(
                        "{}:{}: unterminated quoted string",
                        location.file.display(),
                        location.line
                    ));
                }

                tokens.push(Token::Quoted(value));
            }
            _ => {
                let mut word = String::new();
                while let Some(&c) = chars.peek() {
                    if c.is_whitespace() || matches!(c, ';' | ',' | '[' | ']' | ':' | '"') {
                        break;
                    }
                    word.push(c);
                    chars.next();
                }
                tokens.push(Token::Word(word));
            }
        }
    }

    Ok(SourceLine { location, tokens })
}

/// Collects preprocessor declarations, then expands them in the source.
fn preprocess(lines: Vec<SourceLine>) -> Result<Vec<SourceLine>, String> {
    let definitions = collect_definitions(&lines)?;
    let macros = collect_macros(&lines)?;
    let lines = remove_preprocessor_directives(lines)?;
    let lines = expand_definitions(lines, &definitions)?;
    expand_macros(lines, &macros)
}

fn collect_definitions(_lines: &[SourceLine]) -> Result<Definitions, String> {
    Err("definition collection is not implemented yet".into())
}

fn collect_macros(_lines: &[SourceLine]) -> Result<Macros, String> {
    Err("macro collection is not implemented yet".into())
}

fn remove_preprocessor_directives(_lines: Vec<SourceLine>) -> Result<Vec<SourceLine>, String> {
    Err("preprocessor directive removal is not implemented yet".into())
}

fn expand_definitions(
    _lines: Vec<SourceLine>,
    _definitions: &Definitions,
) -> Result<Vec<SourceLine>, String> {
    Err("definition expansion is not implemented yet".into())
}

fn expand_macros(_lines: Vec<SourceLine>, _macros: &Macros) -> Result<Vec<SourceLine>, String> {
    Err("macro expansion is not implemented yet".into())
}

fn parse_program(_lines: Vec<SourceLine>) -> Result<Program, String> {
    Err("parsing is not implemented yet".into())
}

fn layout_program(_program: Program) -> Result<LaidOutProgram, String> {
    Err("layout and label resolution are not implemented yet".into())
}

fn encode_program(_program: LaidOutProgram) -> Result<Vec<u8>, String> {
    Err("instruction and data encoding are not implemented yet".into())
}

#[cfg(test)]
mod tests {
    use super::*;

    fn location() -> SourceLocation {
        SourceLocation {
            file: PathBuf::from("test.asm"),
            line: 1,
        }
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
}
