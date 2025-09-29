; library.asm
; Refactored to match lecture style using YASM struc for symbolic offsets.
; Depends on Book struc defined in book.asm (must assemble together and share labels).
;
; C struct representations:
; struct Book { char isbn[13]; char title[50]; float price; int quantity; };
; struct Library { struct Book books[5]; int count; };
; Book_size = 72, Library_size = 5*72 + 4 = 364.
;
; Functions:
;   struct Library* initialiseLibrary(void);
;   int addBook(struct Library* lib, struct Book* book);
;   struct Book* searchBookByISBN(struct Library* lib, char* isbn);

default rel

extern malloc

global initialiseLibrary
global addBook
global searchBookByISBN

; Repeat Book structure (must match book.asm) to have its symbolic offsets/size.
struc Book
    b_isbn      resb 13
    b_title     resb 50
    align 4
    b_price     resd 1
    b_quantity  resd 1
endstruc

; Local definition of Library structure for offsets.
struc Library
	L_books     resb (5 * Book_size) ; 0..359
	L_count     resd 1               ; 360..363
endstruc

SECTION .text

; Allocate and initialise an empty Library
initialiseLibrary:
    push    rbp
    mov     rbp, rsp
    ; Maintain alignment: rsp is 16-byte aligned after push rbp? No (push subtracts 8) -> subtract 8 more.
    sub     rsp, 8
    mov     edi, Library_size
    call    malloc
    test    rax, rax
    jz      .il_done
    mov     dword [rax + L_count], 0
.il_done:
    add     rsp, 8
    leave
    ret

; int addBook(struct Library* lib, struct Book* book)
; RDI=lib, RSI=book
addBook:
    push    rbp
    mov     rbp, rsp
    ; No locals needed; purely register based
    mov     eax, [rdi + L_count]
    cmp     eax, 5
    jl      .space_available
    ; Library full path: try quantity update
    mov     ecx, 0
.full_search_loop:
    cmp     ecx, 5
    jge     .not_found_full
    mov     edx, ecx
    imul    edx, Book_size
    lea     r8, [rdi + L_books + rdx]
    mov     r9, 13
    mov     r10, rsi
    mov     r11, r8
.cmp_isbn_full:
    mov     al, [r10]
    mov     bl, [r11]
    cmp     al, bl
    jne     .next_book_full
    dec     r9
    jz      .isbn_match_full
    inc     r10
    inc     r11
    jmp     .cmp_isbn_full
.next_book_full:
    inc     ecx
    jmp     .full_search_loop
.isbn_match_full:
    mov     edx, [rsi + b_quantity]
    add     [r8 + b_quantity], edx
    mov     eax, 1
    jmp     .add_return
.not_found_full:
    xor     eax, eax
    jmp     .add_return

.space_available:
    mov     ecx, eax
    imul    ecx, Book_size
    lea     r8, [rdi + L_books + rcx]
    mov     rcx, (Book_size/8)
    mov     rdx, rsi
    mov     r9, r8
.copy_loop:
    mov     rax, [rdx]
    mov     [r9], rax
    add     rdx, 8
    add     r9, 8
    loop    .copy_loop
    mov     eax, [rdi + L_count]
    inc     eax
    mov     [rdi + L_count], eax
    mov     eax, 1

.add_return:
    leave
    ret

; struct Book* searchBookByISBN(struct Library* lib, char* isbn)
; RDI=lib, RSI=isbn
searchBookByISBN:
    push    rbp
    mov     rbp, rsp
    mov     eax, [rdi + L_count]
    test    eax, eax
    jz      .search_not_found
    mov     ecx, 0
.search_loop:
    cmp     ecx, eax
    jge     .search_not_found
    mov     edx, ecx
    imul    edx, Book_size
    lea     r8, [rdi + L_books + rdx]
    mov     r9, 13
    mov     r10, rsi
    mov     r11, r8
.cmp_isbn_search:
    mov     al, [r10]
    mov     bl, [r11]
    cmp     al, bl
    jne     .next_search
    dec     r9
    jz      .found_match
    inc     r10
    inc     r11
    jmp     .cmp_isbn_search
.next_search:
    inc     ecx
    jmp     .search_loop
.found_match:
    mov     rax, r8
    leave
    ret
.search_not_found:
    xor     eax, eax
    leave
    ret

section .note.GNU-stack noalloc noexec nowrite

