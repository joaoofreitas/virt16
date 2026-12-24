mod assembler;

use std::path::PathBuf;

fn main() {
    if let Err(error) = run() {
        eprintln!("Error: {error}");
        std::process::exit(1);
    }
}

fn run() -> Result<(), String> {
    let args = std::env::args().skip(1);
    let program_name = "virt16as";
    let args: Vec<String> = args.collect();

    if args.iter().any(|arg| arg == "-h" || arg == "--help") {
        println!("Usage: {program_name} <input_file>");
        println!("Options:");
        println!("  -h, --help       Show help");
        println!(
            "  -o, --output     Specify the output file (default: build/<input_file_stem>.bin)"
        );

        return Ok(());
    }

    let Some(input) = args.first().map(PathBuf::from) else {
        return Err(format!(
            "Usage: {program_name} <input_file> [-o <output_file>]"
        ));
    };

    let output = match args.as_slice() {
        [_input] => {
            let stem = input
                .file_stem()
                .ok_or_else(|| format!("invalid input path: {}", input.display()))?;
            PathBuf::from("build").join(stem).with_extension("bin")
        }
        [_input, option, output] if option == "-o" || option == "--output" => PathBuf::from(output),
        _ => {
            return Err(format!(
                "Usage: {program_name} <input_file> [-o <output_file>]"
            ));
        }
    };

    let assembled = assembler::assemble(&input)?;

    if let Some(parent) = output.parent().filter(|path| !path.as_os_str().is_empty()) {
        std::fs::create_dir_all(parent)
            .map_err(|error| format!("could not create {}: {error}", parent.display()))?;
    }
    std::fs::write(&output, assembled.binary)
        .map_err(|error| format!("could not write {}: {error}", output.display()))?;
    let debug_path = output.with_extension("debug");
    std::fs::write(&debug_path, assembled.debug)
        .map_err(|error| format!("could not write {}: {error}", debug_path.display()))?;
    let data_path = output.with_extension("data");
    std::fs::write(&data_path, assembled.data)
        .map_err(|error| format!("could not write {}: {error}", data_path.display()))?;

    println!("Wrote {}", output.display());
    Ok(())
}
