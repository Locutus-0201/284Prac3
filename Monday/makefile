O_FILES = main.o book.o library.o

a.out: $(O_FILES)
	gcc $(O_FILES) -o a.out -g -m64 -static

main.o: main.c
	gcc -c main.c -g -m64

book.o: submission/book.asm
	yasm -f elf64 -g dwarf2 submission/book.asm -o book.o

library.o: submission/library.asm
	yasm -f elf64 -g dwarf2 submission/library.asm -o library.o

run: a.out
	./a.out

clean:
	rm -rf *.o a.out

.PHONY: run clean