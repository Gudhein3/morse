nasm -o morse.o morse.s -g -f ELF64
cc -o morse morse.o -no-pie -lraylib -lm -lX11
./morse
