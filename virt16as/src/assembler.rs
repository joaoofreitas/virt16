use std::collections::{HashMap, HashSet};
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
    routines: Vec<Routine>,
    places: Vec<PlacedData>,
}

#[derive(Debug, Clone)]
struct Routine {
    name: String,
    location: SourceLocation,
    instructions: Vec<Instruction>,
}

#[derive(Debug, Clone)]
struct Instruction {
    mnemonic: String,
    operands: Vec<Token>,
    location: SourceLocation,
    display: String,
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
    routines: Vec<Routine>,
    labels: HashMap<String, u32>,
    places: Vec<PlacedData>,
}

#[derive(Debug)]
pub struct AssemblyOutput {
    pub binary: Vec<u8>,
    pub debug: String,
    pub data: String,
}

/// Runs the assembler stages and returns the binary image.
pub fn assemble(input_path: &Path) -> Result<AssemblyOutput, String> {
    let lines = load_source(input_path)?;
    let lines = preprocess(lines)?;
    let program = parse_program(lines)?;
    let program = layout_program(program)?;
    encode_program(program)
}

/// Reads and tokenizes source files, expanding imports where they appear.
fn load_source(path: &Path) -> Result<Vec<SourceLine>, String> {
    load_file(path, &mut Vec::new(), &mut HashSet::new())
}

/// Reads one file and recursively loads its imports.
fn load_file(
    path: &Path,
    active_imports: &mut Vec<PathBuf>,
    imported_files: &mut HashSet<PathBuf>,
) -> Result<Vec<SourceLine>, String> {
    let path = path
        .canonicalize()
        .map_err(|error| format!("could not access {}: {error}", path.display()))?;

    if active_imports.contains(&path) {
        return Err(format!("import cycle involving {}", path.display()));
    }
    if !imported_files.insert(path.clone()) {
        return Ok(Vec::new());
    }

    active_imports.push(path.clone());
    let result = load_file_contents(&path, active_imports, imported_files);
    active_imports.pop();
    result
}

fn load_file_contents(
    path: &Path,
    active_imports: &mut Vec<PathBuf>,
    imported_files: &mut HashSet<PathBuf>,
) -> Result<Vec<SourceLine>, String> {
    let source = std::fs::read_to_string(path)
        .map_err(|error| format!("could not read {}: {error}", path.display()))?;
    let mut lines = Vec::new();

    for (line_index, text) in source.lines().enumerate() {
        let location = SourceLocation {
            file: path.to_path_buf(),
            line: line_index + 1,
        };
        let line = lex_line(text, location)?;

        if line.tokens.is_empty() {
            continue;
        }

        let import_name = match line.tokens.as_slice() {
            [Token::Word(directive), Token::Quoted(name)] if directive == "@import" => {
                Some(name.as_str())
            }
            [Token::Word(directive), Token::Word(name)] if directive == "@import" => {
                Some(name.as_str())
            }
            [Token::Word(directive), ..] if directive == "@import" => {
                return Err(format!(
                    "{}:{}: @import expects one path",
                    line.location.file.display(),
                    line.location.line
                ));
            }
            _ => None,
        };

        if let Some(import_name) = import_name {
            let import_path = path.parent().unwrap_or(Path::new(".")).join(import_name);
            let mut imported =
                load_file(&import_path, active_imports, imported_files).map_err(|error| {
                    format!(
                        "{}:{}: {error}",
                        line.location.file.display(),
                        line.location.line
                    )
                })?;
            lines.append(&mut imported);
        } else {
            lines.push(line);
        }
    }

    Ok(lines)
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
    let lines = expand_definitions(lines, &definitions)?;
    let macros = collect_macros(&lines)?;
    let lines = remove_preprocessor_directives(lines)?;
    expand_macros(lines, &macros)
}

fn directive(line: &SourceLine) -> Option<&str> {
    match line.tokens.first() {
        Some(Token::Word(word)) => Some(word),
        _ => None,
    }
}

fn collect_definitions(lines: &[SourceLine]) -> Result<Definitions, String> {
    let mut definitions = HashMap::new();
    for line in lines {
        if directive(line) != Some("@define") {
            continue;
        }
        let name = match line.tokens.get(1) {
            Some(Token::Word(name)) if line.tokens.len() > 2 => name.clone(),
            _ => return Err(error_at(&line.location, "@define expects a name and value")),
        };
        if definitions
            .insert(name.clone(), line.tokens[2..].to_vec())
            .is_some()
        {
            return Err(error_at(
                &line.location,
                &format!("duplicate definition {name}"),
            ));
        }
    }
    Ok(definitions)
}

fn collect_macros(lines: &[SourceLine]) -> Result<Macros, String> {
    let mut macros = HashMap::new();
    let mut index = 0;
    while index < lines.len() {
        if directive(&lines[index]) != Some("@macro") {
            index += 1;
            continue;
        }
        let (name, parameters) = parse_macro_header(&lines[index])?;
        let mut end = index + 1;
        while end < lines.len() && directive(&lines[end]) != Some("@endmacro") {
            if directive(&lines[end]) == Some("@macro") {
                return Err(error_at(
                    &lines[end].location,
                    "nested macros are not supported",
                ));
            }
            end += 1;
        }
        if end == lines.len() {
            return Err(error_at(
                &lines[index].location,
                &format!("macro {name} is missing @endmacro"),
            ));
        }
        if macros
            .insert(
                name.clone(),
                MacroDefinition {
                    parameters,
                    body: lines[index + 1..end].to_vec(),
                },
            )
            .is_some()
        {
            return Err(error_at(
                &lines[index].location,
                &format!("duplicate macro {name}"),
            ));
        }
        index = end + 1;
    }
    Ok(macros)
}

fn parse_macro_header(line: &SourceLine) -> Result<(String, Vec<String>), String> {
    let tokens = &line.tokens;
    if tokens.len() < 4
        || !matches!(tokens.first(), Some(Token::Word(word)) if word == "@macro")
        || !matches!(tokens.get(2), Some(Token::Punctuation('[')))
        || !matches!(tokens.last(), Some(Token::Punctuation(']')))
    {
        return Err(error_at(
            &line.location,
            "expected @macro NAME [parameters]",
        ));
    }
    let name = match &tokens[1] {
        Token::Word(name) => name.clone(),
        _ => return Err(error_at(&line.location, "expected macro name")),
    };
    let mut parameters = Vec::new();
    for argument in split_arguments(&tokens[3..tokens.len() - 1], &line.location)? {
        match argument.as_slice() {
            [Token::Word(parameter)] => parameters.push(parameter.clone()),
            _ => return Err(error_at(&line.location, "expected macro parameter name")),
        }
    }
    let unique: HashSet<_> = parameters.iter().collect();
    if unique.len() != parameters.len() {
        return Err(error_at(&line.location, "duplicate macro parameter"));
    }
    Ok((name, parameters))
}

fn remove_preprocessor_directives(lines: Vec<SourceLine>) -> Result<Vec<SourceLine>, String> {
    let mut output = Vec::new();
    let mut index = 0;
    while index < lines.len() {
        match directive(&lines[index]) {
            Some("@define") => index += 1,
            Some("@macro") => {
                index += 1;
                while index < lines.len() && directive(&lines[index]) != Some("@endmacro") {
                    index += 1;
                }
                if index == lines.len() {
                    return Err(error_at(
                        &lines[index - 1].location,
                        "macro is missing @endmacro",
                    ));
                }
                index += 1;
            }
            Some("@endmacro") => {
                return Err(error_at(&lines[index].location, "unexpected @endmacro"));
            }
            _ => {
                output.push(lines[index].clone());
                index += 1;
            }
        }
    }
    Ok(output)
}

fn expand_definitions(
    lines: Vec<SourceLine>,
    definitions: &Definitions,
) -> Result<Vec<SourceLine>, String> {
    let mut output = Vec::new();
    for mut line in lines {
        let mut tokens = Vec::new();
        for token in line.tokens {
            let Token::Word(word) = &token else {
                tokens.push(token);
                continue;
            };
            let (prefix, name) = if let Some(name) = word.strip_prefix("#%") {
                ("#", name)
            } else if let Some(name) = word.strip_prefix('%') {
                ("", name)
            } else {
                tokens.push(token);
                continue;
            };
            let value = definitions
                .get(name)
                .ok_or_else(|| error_at(&line.location, &format!("unknown definition %{name}")))?;
            let mut value = value.clone();
            if !prefix.is_empty() {
                match value.first_mut() {
                    Some(Token::Word(word)) => word.insert_str(0, prefix),
                    _ => {
                        return Err(error_at(
                            &line.location,
                            &format!("definition %{name} cannot follow #"),
                        ));
                    }
                }
            }
            tokens.extend(value);
        }
        line.tokens = tokens;
        output.push(line);
    }
    Ok(output)
}

fn expand_macros(lines: Vec<SourceLine>, macros: &Macros) -> Result<Vec<SourceLine>, String> {
    let mut output = Vec::new();
    for line in lines {
        output.extend(expand_macro_line(line, macros, &mut Vec::new())?);
    }
    Ok(output)
}

fn expand_macro_line(
    line: SourceLine,
    macros: &Macros,
    active: &mut Vec<String>,
) -> Result<Vec<SourceLine>, String> {
    let Some(Token::Word(call)) = line.tokens.first() else {
        return Ok(vec![line]);
    };
    let Some(name) = call.strip_prefix('@') else {
        return Ok(vec![line]);
    };
    let definition = macros
        .get(name)
        .ok_or_else(|| error_at(&line.location, &format!("unknown macro @{name}")))?;
    let arguments = split_arguments(&line.tokens[1..], &line.location)?;
    if arguments.len() != definition.parameters.len() {
        return Err(error_at(
            &line.location,
            &format!(
                "macro {name} expects {} arguments, got {}",
                definition.parameters.len(),
                arguments.len()
            ),
        ));
    }
    if active.iter().any(|item| item == name) {
        return Err(error_at(
            &line.location,
            &format!("recursive macro expansion of @{name}"),
        ));
    }
    let replacements: HashMap<_, _> = definition
        .parameters
        .iter()
        .cloned()
        .zip(arguments)
        .collect();
    active.push(name.to_owned());
    let result = expand_macro_body(definition, &replacements, macros, active);
    active.pop();
    result
}

fn expand_macro_body(
    definition: &MacroDefinition,
    replacements: &HashMap<String, Vec<Token>>,
    macros: &Macros,
    active: &mut Vec<String>,
) -> Result<Vec<SourceLine>, String> {
    let mut output = Vec::new();
    for body_line in &definition.body {
        let mut line = body_line.clone();
        let mut tokens = Vec::new();
        for token in &line.tokens {
            let Token::Word(word) = token else {
                tokens.push(token.clone());
                continue;
            };
            let (prefix, name) = word
                .strip_prefix('#')
                .map_or(("", word.as_str()), |name| ("#", name));
            let Some(value) = replacements.get(name) else {
                tokens.push(token.clone());
                continue;
            };
            let mut value = value.clone();
            if !prefix.is_empty() {
                match value.first_mut() {
                    Some(Token::Word(word)) => word.insert_str(0, prefix),
                    _ => {
                        return Err(error_at(
                            &line.location,
                            "macro parameter after # must be a word",
                        ));
                    }
                }
            }
            tokens.extend(value);
        }
        line.tokens = tokens;
        output.extend(expand_macro_line(line, macros, active)?);
    }
    Ok(output)
}

fn split_arguments(tokens: &[Token], location: &SourceLocation) -> Result<Vec<Vec<Token>>, String> {
    if tokens.is_empty() {
        return Ok(Vec::new());
    }
    let mut arguments = vec![Vec::new()];
    for token in tokens {
        if token == &Token::Punctuation(',') {
            if arguments.last().is_some_and(Vec::is_empty) {
                return Err(error_at(location, "empty argument"));
            }
            arguments.push(Vec::new());
        } else if let Some(argument) = arguments.last_mut() {
            argument.push(token.clone());
        }
    }
    if arguments.last().is_some_and(Vec::is_empty) {
        return Err(error_at(location, "empty argument"));
    }
    Ok(arguments)
}

fn parse_program(lines: Vec<SourceLine>) -> Result<Program, String> {
    let mut routines = Vec::new();
    let mut places = Vec::new();
    let mut current: Option<Routine> = None;
    let mut index = 0;
    while index < lines.len() {
        let line = &lines[index];
        if directive(line) == Some(".PLACE") {
            let (place, next) = parse_place(&lines, index)?;
            places.push(place);
            index = next;
            continue;
        }

        let mut start = 0;
        if let [Token::Word(name), Token::Punctuation(':'), ..] = line.tokens.as_slice() {
            if !name.starts_with('.') {
                return Err(error_at(&line.location, "labels must start with '.'"));
            }
            if let Some(routine) = current.take() {
                routines.push(routine);
            }
            current = Some(Routine {
                name: name.clone(),
                location: line.location.clone(),
                instructions: Vec::new(),
            });
            start = 2;
        }
        if start == line.tokens.len() {
            index += 1;
            continue;
        }
        let routine = current.as_mut().ok_or_else(|| {
            error_at(
                &line.location,
                "instruction appears before the first routine label",
            )
        })?;
        let mnemonic = match line.tokens.get(start) {
            Some(Token::Word(mnemonic)) => mnemonic.clone(),
            _ => return Err(error_at(&line.location, "expected instruction mnemonic")),
        };
        if mnemonic.starts_with('@') || mnemonic.starts_with('.') {
            return Err(error_at(
                &line.location,
                &format!("unexpected directive {mnemonic}"),
            ));
        }
        routine.instructions.push(Instruction {
            mnemonic,
            operands: line.tokens[start + 1..].to_vec(),
            location: line.location.clone(),
            display: render_tokens(&line.tokens[start..]),
        });
        index += 1;
    }
    if let Some(routine) = current {
        routines.push(routine);
    }
    Ok(Program { routines, places })
}

fn parse_place(lines: &[SourceLine], start: usize) -> Result<(PlacedData, usize), String> {
    let line = &lines[start];
    let address = match line.tokens.get(1) {
        Some(Token::Word(address)) => parse_word(address, 16, &line.location)?,
        _ => return Err(error_at(&line.location, ".PLACE expects an address")),
    };
    match line.tokens.get(2) {
        Some(Token::Quoted(text)) => {
            if line.tokens.len() != 3 {
                return Err(error_at(
                    &line.location,
                    "unexpected token after .PLACE string",
                ));
            }
            let values = text
                .chars()
                .map(|c| {
                    u16::try_from(c as u32)
                        .map(PlaceValue::Word)
                        .map_err(|_| error_at(&line.location, "character exceeds 16 bits"))
                })
                .collect::<Result<Vec<_>, _>>()?;
            Ok((
                PlacedData {
                    address,
                    values,
                    location: line.location.clone(),
                },
                start + 1,
            ))
        }
        Some(Token::Punctuation('[')) => {
            let mut values = Vec::new();
            let mut line_index = start;
            let mut token_index = 3;
            loop {
                if line_index == lines.len() {
                    return Err(error_at(&line.location, "unterminated .PLACE array"));
                }
                let current = &lines[line_index];
                while token_index < current.tokens.len() {
                    match &current.tokens[token_index] {
                        Token::Punctuation(',') => {}
                        Token::Punctuation(']') => {
                            if token_index + 1 != current.tokens.len() {
                                return Err(error_at(
                                    &current.location,
                                    "unexpected token after .PLACE array",
                                ));
                            }
                            return Ok((
                                PlacedData {
                                    address,
                                    values,
                                    location: line.location.clone(),
                                },
                                line_index + 1,
                            ));
                        }
                        Token::Word(value) if value.starts_with('.') => {
                            values.push(PlaceValue::Label(value.clone()));
                        }
                        Token::Word(value) => {
                            values.push(PlaceValue::Word(parse_word(value, 16, &current.location)?))
                        }
                        _ => {
                            return Err(error_at(&current.location, "invalid .PLACE array value"));
                        }
                    }
                    token_index += 1;
                }
                line_index += 1;
                token_index = 0;
            }
        }
        _ => Err(error_at(
            &line.location,
            ".PLACE expects a quoted string or '['",
        )),
    }
}

fn layout_program(mut program: Program) -> Result<LaidOutProgram, String> {
    let main = program
        .routines
        .iter()
        .position(|routine| routine.name == ".main")
        .ok_or_else(|| "missing .main routine".to_owned())?;
    if program
        .routines
        .iter()
        .filter(|r| r.name == ".main")
        .count()
        > 1
    {
        return Err("duplicate .main routine".into());
    }
    if main != 0 {
        let routine = program.routines.remove(main);
        program.routines.insert(0, routine);
    }
    let mut labels = HashMap::new();
    let mut address = 0u32;
    for routine in &program.routines {
        if labels.insert(routine.name.clone(), address).is_some() {
            return Err(error_at(
                &routine.location,
                &format!("duplicate routine label {}", routine.name),
            ));
        }
        for instruction in &routine.instructions {
            address += 2;
            if address > 65_536 {
                return Err(error_at(&instruction.location, "program exceeds memory"));
            }
        }
    }
    Ok(LaidOutProgram {
        routines: program.routines,
        labels,
        places: program.places,
    })
}

fn encode_program(program: LaidOutProgram) -> Result<AssemblyOutput, String> {
    let mut memory = vec![None; 65_536];
    let mut debug_lines = Vec::new();
    let mut address = 0u32;
    for routine in &program.routines {
        for instruction in &routine.instructions {
            let value = encode_instruction(instruction, &program.labels)?;
            write_word(
                &mut memory,
                address,
                (value >> 16) as u16,
                &instruction.location,
            )?;
            write_word(
                &mut memory,
                address + 1,
                value as u16,
                &instruction.location,
            )?;
            address += 2;
            debug_lines.push(instruction.display.clone());
        }
    }
    for place in &program.places {
        for (offset, value) in place.values.iter().enumerate() {
            let word = match value {
                PlaceValue::Word(word) => *word,
                PlaceValue::Label(name) => {
                    u16::try_from(*program.labels.get(name).ok_or_else(|| {
                        error_at(&place.location, &format!("unknown label {name}"))
                    })?)
                    .map_err(|_| error_at(&place.location, "placed label is out of range"))?
                }
            };
            write_word(
                &mut memory,
                place.address as u32 + offset as u32,
                word,
                &place.location,
            )?;
        }
    }
    let mut binary = Vec::new();
    if let Some(last) = memory.iter().rposition(Option::is_some) {
        for word in &memory[..=last] {
            binary.extend_from_slice(&word.unwrap_or(0).to_le_bytes());
        }
    }
    let debug = if debug_lines.is_empty() {
        String::new()
    } else {
        format!("{}\n", debug_lines.join("\n"))
    };
    let mut data = String::from("Routines:\n");
    for routine in &program.routines {
        data.push_str(&format!(
            "{}: 0x{:04X} ({} instructions)\n",
            routine.name,
            program.labels[&routine.name],
            routine.instructions.len()
        ));
    }
    data.push_str("\nPlaced data:\n");
    for place in &program.places {
        data.push_str(&format!(
            "0x{:04X}: {} words\n",
            place.address,
            place.values.len()
        ));
    }
    Ok(AssemblyOutput {
        binary,
        debug,
        data,
    })
}

fn write_word(
    memory: &mut [Option<u16>],
    address: u32,
    word: u16,
    location: &SourceLocation,
) -> Result<(), String> {
    let slot = memory
        .get_mut(address as usize)
        .ok_or_else(|| error_at(location, "memory address exceeds 0xFFFF"))?;
    if slot.is_some() {
        return Err(error_at(
            location,
            &format!("memory overlap at 0x{address:04X}"),
        ));
    }
    *slot = Some(word);
    Ok(())
}

fn encode_instruction(
    instruction: &Instruction,
    labels: &HashMap<String, u32>,
) -> Result<u32, String> {
    let args = split_arguments(&instruction.operands, &instruction.location)?;
    let mnemonic = instruction.mnemonic.as_str();
    match mnemonic {
        "LOAD" => {
            check_count(instruction, &args, 2)?;
            let x = register(arg_word(instruction, &args, 0)?, &instruction.location)?;
            let source = arg_word(instruction, &args, 1)?;
            if let Some(value) = source.strip_prefix('#') {
                Ok(((x as u32) << 22)
                    | resolve_value(value, 10, labels, &instruction.location)? as u32)
            } else {
                let y = register(source, &instruction.location)?;
                Ok((1 << 27) | ((x as u32) << 22) | ((y as u32) << 17))
            }
        }
        "STORE" | "MOV" | "NOT" | "CMP" => {
            check_count(instruction, &args, 2)?;
            let x = register(arg_word(instruction, &args, 0)?, &instruction.location)?;
            let y = register(arg_word(instruction, &args, 1)?, &instruction.location)?;
            let opcode = match mnemonic {
                "STORE" => 0x02,
                "MOV" => 0x03,
                "NOT" => 0x0B,
                _ => 0x0E,
            };
            Ok((opcode << 27) | ((x as u32) << 22) | ((y as u32) << 17))
        }
        "ADD" | "SUB" | "AND" | "OR" | "XOR" | "SHL" | "SHR" => {
            check_count(instruction, &args, 3)?;
            let x = register(arg_word(instruction, &args, 0)?, &instruction.location)?;
            let y = register(arg_word(instruction, &args, 1)?, &instruction.location)?;
            let z = register(arg_word(instruction, &args, 2)?, &instruction.location)?;
            let opcode = match mnemonic {
                "ADD" => 0x06,
                "SUB" => 0x07,
                "AND" => 0x08,
                "OR" => 0x09,
                "XOR" => 0x0A,
                "SHL" => 0x0C,
                _ => 0x0D,
            };
            Ok((opcode << 27) | ((x as u32) << 22) | ((y as u32) << 17) | ((z as u32) << 12))
        }
        "MUL" | "MULH" | "MULHU" | "DIV" | "DIVU" | "REM" | "REMU" => {
            check_count(instruction, &args, 3)?;
            let x = register(arg_word(instruction, &args, 0)?, &instruction.location)?;
            let y = register(arg_word(instruction, &args, 1)?, &instruction.location)?;
            let z = register(arg_word(instruction, &args, 2)?, &instruction.location)?;
            let operation = match mnemonic {
                "MUL" => 0,
                "MULH" => 1,
                "MULHU" => 2,
                "DIV" => 3,
                "DIVU" => 4,
                "REM" => 5,
                _ => 6,
            };
            Ok((0x1f << 27)
                | ((x as u32) << 22)
                | ((y as u32) << 17)
                | ((z as u32) << 12)
                | operation)
        }
        "INC" | "DEC" | "PUSH" | "POP" => {
            check_count(instruction, &args, 1)?;
            let x = register(arg_word(instruction, &args, 0)?, &instruction.location)?;
            let opcode = match mnemonic {
                "INC" => 0x04,
                "DEC" => 0x05,
                "PUSH" => 0x17,
                _ => 0x18,
            };
            Ok((opcode << 27) | ((x as u32) << 22))
        }
        "JMP" | "JZ" | "JE" | "JNE" | "JG" | "JL" | "CALL" | "JC" => {
            check_count(instruction, &args, 1)?;
            let target = arg_word(instruction, &args, 0)?;
            let address = resolve_value(target, 10, labels, &instruction.location)?;
            let opcode = match mnemonic {
                "JMP" => 0x0F,
                "JZ" => 0x10,
                "JE" => 0x11,
                "JNE" => 0x12,
                "JG" => 0x13,
                "JL" => 0x14,
                "CALL" => 0x15,
                _ => 0x1B,
            };
            Ok((opcode << 27) | address as u32)
        }
        "RET" | "HLT" | "NOP" | "EI" | "DI" | "RETI" => {
            check_count(instruction, &args, 0)?;
            let opcode = match mnemonic {
                "RET" => 0x16,
                "HLT" => 0x19,
                "NOP" => 0x1A,
                "EI" => 0x1C,
                "DI" => 0x1D,
                _ => 0x1E,
            };
            Ok(opcode << 27)
        }
        _ => Err(error_at(
            &instruction.location,
            &format!("unknown instruction {mnemonic}"),
        )),
    }
}

fn check_count(
    instruction: &Instruction,
    args: &[Vec<Token>],
    expected: usize,
) -> Result<(), String> {
    if args.len() == expected {
        Ok(())
    } else {
        Err(error_at(
            &instruction.location,
            &format!(
                "{} expects {expected} operands, got {}",
                instruction.mnemonic,
                args.len()
            ),
        ))
    }
}

fn arg_word<'a>(
    instruction: &Instruction,
    args: &'a [Vec<Token>],
    index: usize,
) -> Result<&'a str, String> {
    match args.get(index).map(Vec::as_slice) {
        Some([Token::Word(word)]) => Ok(word),
        _ => Err(error_at(
            &instruction.location,
            "expected one word for operand",
        )),
    }
}

fn register(text: &str, location: &SourceLocation) -> Result<u8, String> {
    match text {
        "SP" => Ok(16),
        "A" => Ok(17),
        _ => match text.strip_prefix('R').and_then(|n| n.parse::<u8>().ok()) {
            Some(n) if n <= 15 => Ok(n),
            _ => Err(error_at(location, &format!("invalid register {text}"))),
        },
    }
}

fn resolve_value(
    text: &str,
    radix: u32,
    labels: &HashMap<String, u32>,
    location: &SourceLocation,
) -> Result<u16, String> {
    if let Some(address) = labels.get(text) {
        return u16::try_from(*address)
            .map_err(|_| error_at(location, &format!("label {text} is out of range")));
    }
    parse_word(text, radix, location)
}

fn parse_word(text: &str, default_radix: u32, location: &SourceLocation) -> Result<u16, String> {
    let (digits, radix) = if let Some(value) = text.strip_prefix("0x").or(text.strip_prefix("0X")) {
        (value, 16)
    } else if let Some(value) = text.strip_prefix("0b").or(text.strip_prefix("0B")) {
        (value, 2)
    } else {
        (text, default_radix)
    };
    u16::from_str_radix(digits, radix)
        .map_err(|_| error_at(location, &format!("invalid 16-bit value {text}")))
}

fn render_tokens(tokens: &[Token]) -> String {
    let mut text = String::new();
    for token in tokens {
        match token {
            Token::Word(word) => {
                if !text.is_empty() && !text.ends_with([' ', '[']) {
                    text.push(' ');
                }
                text.push_str(word);
            }
            Token::Quoted(value) => {
                if !text.is_empty() && !text.ends_with([' ', '[']) {
                    text.push(' ');
                }
                text.push('"');
                text.push_str(value);
                text.push('"');
            }
            Token::Punctuation(',') => {
                text = text.trim_end().to_owned();
                text.push_str(", ");
            }
            Token::Punctuation('[') => {
                if !text.ends_with(' ') {
                    text.push(' ');
                }
                text.push('[');
            }
            Token::Punctuation(']') => {
                text = text.trim_end().to_owned();
                text.push(']');
            }
            Token::Punctuation(':') => {
                text = text.trim_end().to_owned();
                text.push(':');
            }
            Token::Punctuation(other) => text.push(*other),
        }
    }
    text.trim().to_owned()
}

fn error_at(location: &SourceLocation, message: &str) -> String {
    format!("{}:{}: {message}", location.file.display(), location.line)
}

#[cfg(test)]
#[path = "assembler_tests.rs"]
mod tests;
