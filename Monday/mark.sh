#!/bin/bash

# Simple Assembly Marker for COS284 Practical 3
# Compiles and runs the combined test for all assembly functions

echo "COS284 Practical 3 - Assembly Code Marker"
echo "========================================="
echo ""

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Check if submission directory exists
SUBMISSION_DIR="$SCRIPT_DIR/submission"
if [ ! -d "$SUBMISSION_DIR" ]; then
    echo "ERROR: Submission directory not found at $SUBMISSION_DIR"
    echo "Please ensure the submission folder exists with book.asm and library.asm"
    exit 1
fi

# Check if required assembly files exist
BOOK_ASM="$SUBMISSION_DIR/book.asm"
LIBRARY_ASM="$SUBMISSION_DIR/library.asm"

if [ ! -f "$BOOK_ASM" ]; then
    echo "ERROR: book.asm not found in submission directory"
    echo "Expected location: $BOOK_ASM"
    exit 1
fi

if [ ! -f "$LIBRARY_ASM" ]; then
    echo "ERROR: library.asm not found in submission directory"
    echo "Expected location: $LIBRARY_ASM"
    exit 1
fi

# Check if required tools are available
if ! command -v gcc &> /dev/null; then
    echo "ERROR: GCC compiler not found. Please install GCC."
    exit 1
fi

if ! command -v yasm &> /dev/null; then
    echo "ERROR: YASM assembler not found. Please install YASM."
    exit 1
fi

# Change to the script directory
cd "$SCRIPT_DIR"

# Clean any previous build
make clean > /dev/null 2>&1

# Compile the project
echo "Compiling..."
make 2>&1

# Check if compilation was successful
if [ $? -ne 0 ]; then
    echo "ERROR: Compilation failed!"
    exit 1
fi

echo "Compilation successful. Running tests..."
echo ""

# Run the tests
./a.out

# Clean up
make clean > /dev/null 2>&1

echo ""
echo "Marking completed."