# Simple Assembly Marker for COS284 Practical 3

This folder contains a simplified marking system that combines all 4 assembly tasks into a single test that outputs the total marks gained.

## Overview

The marking system tests the following assembly functions:

- **Task 1 (15 marks)**: `allocateBook` function - Tests dynamic memory allocation and struct initialization
- **Task 2 (5 marks)**: `initialiseLibrary` function - Tests library initialization  
- **Task 3 (30 marks)**: `addBook` function - Tests adding books to library with validation
- **Task 4 (10 marks)**: `searchBookByISBN` function - Tests searching for books by ISBN

**Total possible marks: 60**

## Prerequisites

- GCC compiler
- YASM assembler  
- Student's assembly files (`book.asm` and `library.asm`) in `./submission/` directory

## Usage

Simply run the marking script:

```bash
./mark.sh
```

## File Structure

```
combined-marker/
├── main.c           # Combined test for all 4 tasks
├── makefile         # Builds the complete test program
├── mark.sh          # Simple script to compile and run tests
├── README.md        # This file
└── submission/      # Student assembly files go here
    ├── book.asm
    └── library.asm
```

## Expected Student Submission Structure

The marker expects the following files in the submission directory:

```
submission/
├── book.asm         # Assembly implementation for allocateBook function
└── library.asm      # Assembly implementation for library functions
```

## Output

The marker will:

1. Compile the student assembly files with the test program
2. Run all tests sequentially
3. Display results for each task
4. Show final summary with total marks and percentage

Example output:
```
================================================================
COS284 Practical 3 - Assembly Function Tester
================================================================

=== TASK 1: Testing allocateBook function ===
Test 1 Passed: Allocation Success.
Test 2 Passed: ISBN Correct.
Test 3 Passed: Title Correct.
Test 4 Passed: Price Correct.
Test 5 Passed: Quantity Correct.
Task 1 Marks: 15/15

=== TASK 2: Testing initialiseLibrary function ===
Test 1 Passed: Allocation Success.
Test 2 Passed: Initial count is zero.
Task 2 Marks: 5/5

[... similar output for tasks 3-4 ...]

================================================================
FINAL RESULTS
================================================================
Total Marks: 60/60
Percentage: 100.0%
================================================================
```