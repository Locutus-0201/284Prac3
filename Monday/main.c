#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

// Book and Library structure definitions
struct Book {
    char isbn[13];
    char title[50];
    float price;
    int quantity;
};

struct Library {
    struct Book books[5];
    int count;
};

// Assembly function declarations
extern struct Book* allocateBook(char* isbn, char* title, float price, int quantity);
extern struct Library* initialiseLibrary(void);
extern int addBook(struct Library* lib, struct Book* book);
extern struct Book* searchBookByISBN(struct Library* lib, char* isbn);

// Global marks counter
int total_marks = 0;

// Task 1: Test allocateBook function (15 marks total)
void gradeAllocateBook() {
    int marks = 0;
    float epsilon = 0.001;
    
    printf("=== TASK 1: Testing allocateBook function ===\n");
    
    struct Book *book1 = allocateBook("978-1234567890", "Sample Title", 29.99, 100);

    if (book1 == NULL) {
        printf("Test 1 Failed: Allocation Failed.\n");
    } else {
        marks += 3; // 3 marks for successful allocation
        printf("Test 1 Passed: Allocation Success.\n");

        if (strncmp(book1->isbn, "978-1234567890", 13) == 0) {
            marks += 3; // 3 marks for correct ISBN
            printf("Test 2 Passed: ISBN Correct.\n");
        } else {
            printf("Test 2 Failed: ISBN Incorrect.\n");
        }

        if (strncmp(book1->title, "Sample Title", 50) == 0) {
            marks += 3; // 3 marks for correct title
            printf("Test 3 Passed: Title Correct.\n");
        } else {
            printf("Test 3 Failed: Title Incorrect.\n");
        }

        if (fabs(book1->price - 29.99) < epsilon) {
            marks += 3; // 3 marks for correct price
            printf("Test 4 Passed: Price Correct.\n");
        } else {
            printf("Test 4 Failed: Price Incorrect.\n");
        }

        if (book1->quantity == 100) {
            marks += 3; // 3 marks for correct quantity
            printf("Test 5 Passed: Quantity Correct.\n");
        } else {
            printf("Test 5 Failed: Quantity Incorrect.\n");
        }
        
        free(book1);
    }
    
    printf("Task 1 Marks: %d/15\n\n", marks);
    total_marks += marks;
}

// Task 2: Test initialiseLibrary function (5 marks total)
void gradeInitialiseLibrary() {
    int marks = 0;
    
    printf("=== TASK 2: Testing initialiseLibrary function ===\n");
    
    struct Library *lib = initialiseLibrary();

    if (lib == NULL) {
        printf("Test 1 Failed: Allocation Failed.\n");
        return;
    } else {
        marks += 2; // 2 marks for successful allocation
        printf("Test 1 Passed: Allocation Success.\n");
    }

    if (lib->count == 0) {
        marks += 3; // 3 marks for correct initial count
        printf("Test 2 Passed: Initial count is zero.\n");
    } else {
        printf("Test 2 Failed: Initial count is not zero.\n");
    }

    printf("Task 2 Marks: %d/5\n\n", marks);
    total_marks += marks;
}

// Helper function to compare two books
int compareBooks(struct Book *book1, struct Book *book2) {
    return (strcmp(book1->isbn, book2->isbn) == 0) &&
           (strcmp(book1->title, book2->title) == 0) &&
           (fabs(book1->price - book2->price) < 1e-9) &&
           (book1->quantity == book2->quantity);
}

// Task 3: Test addBook function (25 marks total)
void gradeAddBook() {
    int marks = 0;
    
    printf("=== TASK 3: Testing addBook function ===\n");
    
    struct Library *lib = initialiseLibrary();
    if (lib == NULL) {
        printf("Library initialization failed. Cannot proceed with addBook tests.\n");
        return;
    }
    
    struct Book books[6] = {
        {"978-3-16\0", "Book 1\0", 20.0, 1},
        {"978-1-40-3\0", "Book 2\0", 30.0, 1},
        {"978-461-0\0", "Book 3\0", 40.0, 1},
        {"978-1-40-289\0", "Book 4\0", 50.0, 1},
        {"0-289463-4\0", "Book 5\0", 60.0, 1},
        {"978-1-404-1\0", "Book 6\0", 70.0, 1}
    };

    // Add books one by one and check the integrity of existing books
    for (int i = 0; i < 5; ++i) {
        if (addBook(lib, &books[i])) {
            for (int j = 0; j <= i; ++j) {
                if (!compareBooks(&lib->books[j], &books[j])) {
                    printf("Test %d Failed: Integrity of existing books compromised.\n", i + 1);
                    printf("Task 3 Marks: %d/30\n\n", marks);
                    total_marks += marks;
                    return;
                }
            }
            printf("Test %d Passed: Added and verified book %d.\n", i + 1, i + 1);
            marks += 4;
        } else {
            printf("Test %d Failed: Could not add book %d.\n", i + 1, i + 1);
        }
    }

    // Test adding a book to a full library
    if (!addBook(lib, &books[5])) {
        marks += 5;
        printf("Test 6 Passed: Could not add book to full library.\n");
    } else {
        printf("Test 6 Failed: Book added to a full library.\n");
    }

    // Test updating the quantity for an existing book in a full library
    books[0].quantity = 2;
    if (addBook(lib, &books[0]) && lib->books[0].quantity == 3) { // 1 + 2 = 3
        marks += 5;
        printf("Test 7 Passed: Updated quantity for existing book in a full library.\n");
    } else {
        printf("Test 7 Failed: Could not update quantity for existing book in a full library.\n");
    }

    printf("Task 3 Marks: %d/30\n\n", marks);
    total_marks += marks;
}

// Task 4: Test searchBookByISBN function (10 marks total)
void assert_search(struct Library *lib, struct Book *expected, int mark, const char* test_name) {
    char *isbn_ref = expected ? expected->isbn : "Nonexistent ISBN";
    struct Book *result = searchBookByISBN(lib, isbn_ref);
    
    if (result == NULL && expected == NULL) {
        printf("PASS: %s - ISBN %s not found, as expected.\n", test_name, isbn_ref);
        total_marks += mark;
        return;
    }

    if (result == NULL || expected == NULL) {
        printf("FAIL: %s - Mismatch in presence of book with ISBN %s.\n", test_name, isbn_ref);
        return;
    }

    if (strncmp(result->isbn, expected->isbn, 13) == 0 &&
        strcmp(result->title, expected->title) == 0 &&
        fabs(result->price - expected->price) < 1e-6 &&
        result->quantity == expected->quantity) {
        printf("PASS: %s - Book with ISBN %s matches expected book.\n", test_name, isbn_ref);
        total_marks += mark;
    } else {
        printf("FAIL: %s - Book with ISBN %s does not match expected book.\n", test_name, isbn_ref);
    }
}

void gradeSearchBookByISBN() {
    int start_marks = total_marks;
    
    printf("=== TASK 4: Testing searchBookByISBN function ===\n");
    
    struct Library *lib = initialiseLibrary();
    if (lib == NULL || lib->count != 0) {
        printf("FAIL: Library initialisation failed.\n");
        return;
    }

    struct Book book1 = {"978156619", "Title1", 10.0, 1};
    struct Book book2 = {"978030640", "Title2", 15.0, 2};
    struct Book book3 = {"978057507", "Title3", 20.0, 1};

    // Add book1
    if (addBook(lib, &book1) != 1) {
        printf("FAIL: Failed to add book1.\n");
    }
    assert_search(lib, &book1, 2, "Test 1");
    
    // Add book2
    if (addBook(lib, &book2) != 1) {
        printf("FAIL: Failed to add book2.\n");
    }
    assert_search(lib, &book1, 1, "Test 2");  // Confirm book1 is still there
    assert_search(lib, &book2, 2, "Test 3");
    
    // Add book3
    if (addBook(lib, &book3) != 1) {
        printf("FAIL: Failed to add book3.\n");
    }
    assert_search(lib, &book1, 1, "Test 4");  // Confirm book1 is still there
    assert_search(lib, &book2, 1, "Test 5");  // Confirm book2 is still there
    assert_search(lib, &book3, 1, "Test 6");

    // Test searching for a non-existent book
    assert_search(lib, NULL, 2, "Test 7");

    int task_marks = total_marks - start_marks;
    printf("Task 4 Marks: %d/10\n\n", task_marks);
}

int main() {
    printf("================================================================\n");
    printf("COS284 Practical 3 - Assembly Function Tester\n");
    printf("================================================================\n\n");
    
    // Run all tests
    gradeAllocateBook();
    gradeInitialiseLibrary();
    gradeAddBook();
    gradeSearchBookByISBN();
    
    // Final summary
    printf("================================================================\n");
    printf("FINAL RESULTS\n");
    printf("================================================================\n");
    printf("Total Marks: %d/60\n", total_marks);
    printf("Percentage: %.1f%%\n", (total_marks / 60.0) * 100.0);
    printf("================================================================\n");
    
    return 0;
}