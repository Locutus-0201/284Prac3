; book.asm
; Refactored to follow lecture-note style using YASM struc for layout.
; C struct (must match):
; struct Book {
;   char isbn[13];      // offset 0..12
;   char title[50];     // offset 13..62
;   float price;        // aligned to 4 => offset 64..67
;   int quantity;       // offset 68..71
; } // size 72
; We insert 1 byte padding at offset 63 to align price (handled by align 4 in struc).
;
; System V AMD64 calling convention:
; RDI=isbn, RSI=title, XMM0=price, RDX=quantity.
; Returns RAX pointer to allocated + populated Book or NULL.

default rel

extern malloc                   ; void *malloc(size_t size)
global allocateBook

; ------------------------------
; Structure definitions (symbolic offsets)
; Using prefix names to avoid collisions; Book_size auto-generated.
struc Book
	b_isbn      resb 13     ; 0..12
	b_title     resb 50     ; 13..62
	align 4                 ; to 64
	b_price     resd 1      ; 64..67
	b_quantity  resd 1      ; 68..71
endstruc

; (Library struct defined in library.asm)

section .text

; Lecture-style stack frame with rbp and negative offsets
; Local layout (below RBP):
;   -8  : saved isbn pointer
;   -16 : saved title pointer
;   -20 : saved quantity (int, 4 bytes)
;   -24 : padding
;   -32 : saved price (float, 4 bytes) (kept 16-byte total allocation)

ISBN_PTR     equ 8
TITLE_PTR    equ 16
QUANTITY_OFF equ 20
PRICE_OFF    equ 32        ; store price 4 bytes at [rbp-PRICE_OFF]
FRAME_SIZE   equ 32

allocateBook:
	push    rbp
	mov     rbp, rsp
	sub     rsp, FRAME_SIZE       ; RSP now 16-byte aligned for malloc

	; Save incoming arguments to known offsets below RBP
	mov     [rbp - ISBN_PTR], rdi
	mov     [rbp - TITLE_PTR], rsi
	mov     [rbp - QUANTITY_OFF], edx
	movss   [rbp - PRICE_OFF], xmm0

	; Allocate Book
	mov     edi, Book_size
	call    malloc
	test    rax, rax
	jz      .alloc_fail

	; Copy exactly 13 bytes of ISBN (bounded copy – avoids strcpy overflow)
	mov     rsi, [rbp - ISBN_PTR]
	lea     rdi, [rax + b_isbn]
	mov     ecx, 13
.isbn_loop:
	mov     dl, [rsi]
	mov     [rdi], dl
	inc     rsi
	inc     rdi
	dec     ecx
	jnz     .isbn_loop

	; Copy title (up to 49 chars, then force/null terminate – safer equivalent of strncpy)
	mov     rsi, [rbp - TITLE_PTR]
	lea     rdi, [rax + b_title]
	mov     ecx, 49
.title_loop:
	mov     dl, [rsi]
	test    dl, dl
	jz      .title_write_null
	mov     [rdi], dl
	inc     rsi
	inc     rdi
	dec     ecx
	jnz     .title_loop
	jmp     .title_force_null
.title_write_null:
	mov     byte [rdi], 0
	jmp     .title_done
.title_force_null:
	mov     byte [rdi], 0
.title_done:

	; Write price and quantity
	movss   xmm0, [rbp - PRICE_OFF]
	movss   [rax + b_price], xmm0
	mov     edx, [rbp - QUANTITY_OFF]
	mov     [rax + b_quantity], edx
	jmp     .epilogue

.alloc_fail:
	; RAX already NULL

.epilogue:
	leave
	ret

section .note.GNU-stack noalloc noexec nowrite

