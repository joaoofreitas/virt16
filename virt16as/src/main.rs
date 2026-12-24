mod assembler;

fn main() {
    let args: Vec<String> = std::env::args().collect();
    let program_name = &args[0];

    if args.iter().any(|a| a == "-h" || a == "--help") {
        println!("Usage: {} [options] <input_file>\n", program_name);
        println!("Options:");
        println!("  -h, --help                 Show this help message");
        println!(
            "  -o, --output <output_file> Specify output file (default: build/<input_name>.bin)"
        );
        return;
    }

    if args.len() < 2 {
        eprintln!("Error: No input file specified.");
        eprintln!("Usage: {} [options] <input_file>", program_name);
        return;
    }

    let input_file = args[1].clone();
    let output_file = if args.len() > 3 && (args[2] == "-o" || args[2] == "--output") {
        args[3].clone()
    } else {
        let input_path = std::path::Path::new(&input_file);
        let input_stem = input_path.file_stem().unwrap().to_str().unwrap();

        let output_dir = std::path::Path::new("build");
        std::fs::create_dir_all(output_dir).expect("Failed to create build directory");

        let filename = format!("{}.asm", input_stem);
        output_dir.join(filename).to_str().unwrap().to_string()
    };

    println!("Input: {}", input_file);
    println!("Output: {}", output_file);

    // Create & write the file after assembling bytes:
    let assembled_bytes = assembler::assemble(&input_file);
    std::fs::write(&output_file, assembled_bytes).expect("Failed to write output file");
}
