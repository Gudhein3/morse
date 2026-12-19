global main
extern InitWindow
extern WindowShouldClose
extern BeginDrawing
extern DrawRectangle
extern ClearBackground
extern EndDrawing
extern SetTargetFPS
extern IsMouseButtonDown
extern IsKeyDown
extern IsKeyReleased
extern IsMouseButtonReleased
extern printf
extern putchar
extern stdout
extern fflush

;; International standard: https://www.itu.int/dms_pubrec/itu-r/rec/m/R-REC-M.1677-1-200910-I!!PDF-E.pdf
%define DASH_THR 3
%define SPACE_THR 3

;; Setting up stuff
main:
    push rbp
    mov rbp, rsp
    sub rsp, 64

;; Creating a window
    mov rdi, 640
    mov rsi, 480
    mov rdx, title
    call InitWindow

;; Locals
    mov qword [rbp-8], 0              ; Time since press
    mov qword [rbp-16], SPACE_THR+1   ; Time since release
    mov qword [rbp-24], 0             ; 64 bitvector formed payload
    mov qword [rbp-32], 0             ; 8 bit index of the payload

    mov rdi, 20
    call SetTargetFPS
.loop:
;; Beginning of event loop cycle
    call WindowShouldClose
    test al, 1
    jnz .end
    call BeginDrawing
    mov edi, 0xFF802580
    call ClearBackground

;; Is the left mouse button down
    mov rdi, 0
    call IsMouseButtonDown
    test al, 1
    jnz .Lm1
;; Or is the space key down
    mov rdi, ' '
    call IsKeyDown
    test al, 1
    jz .L0
; Then
.Lm1:
;; If v8 < DASH_THR
    mov rax, [rbp-8]
    cmp rax, DASH_THR
    ja .L6
    mov edi, 0xFFA045A0
    call ClearBackground
    jmp .L6e
.L6:
    mov edi, 0xFFF0A5F0
    call ClearBackground
.L6e:
    inc qword [rbp-8]
    mov qword [rbp-16], 0
    jmp .L0e
;; Otherwise, if v16 equals to SPACE_THR
.L0:
    mov rax, [rbp-16]
    cmp rax, SPACE_THR
    jnz .L0e

    mov cl, [rbp-32]
    mov rax, 1
    shl rax, cl
    or rax, [rbp-24]

    push rax
    mov rdi, [alphabet+rax-2]
    call putchar
    pop rax

    mov qword [rbp-24], 0
    mov qword [rbp-32], 0
    mov rdi, [abs stdout]
    call fflush
.L0e:
; End of if

    mov rdi, 0
    call IsMouseButtonReleased
    test al, 1
    jnz .L1p5
    mov rdi, ' '
    call IsKeyReleased
    test al, 1
    jz .L1
.L1p5:
    mov rax, [rbp-8]
    cmp rax, DASH_THR
    ja .L2
    inc byte [rbp-32]
    mov rdi, '.'
    jmp .L2e
.L2:
    mov cl, [rbp-32]
    mov rax, 1
    shl rax, cl
    or [rbp-24], rax
    inc byte [rbp-32]
    mov rdi, '-'

.L2e:
    call putchar
    mov rdi, [abs stdout]
    call fflush
    mov qword [rbp-8], 0

.L1:

    mov cl, 0
;; While cl != v32
.L7:
    mov al, [rbp-32]
    cmp cl, al
    jz .L7e

;; If (v24>>cl)&1 == 1
    mov rax, [rbp-24]
    shr rax, cl
    test rax, 1
    jz .L8

    push rcx
    mov rdi, rcx
    shl rdi, 4
    add rdi, 4
    mov rsi, 16
    mov rdx, 8
    mov rcx, 3
    mov r8d, 0xFF404040
    call DrawRectangle
    pop rcx
    
    jmp .L8e
.L8:
    push rcx
    mov rdi, rcx
    shl rdi, 4
    add rdi, 4
    mov rsi, 16
    mov rdx, 5
    mov rcx, 5
    mov r8d, 0xFF404040
    call DrawRectangle
    pop rcx
.L8e:
    inc cl

    jmp .L7
.L7e:


;; End of event loop cycle
    call EndDrawing
    inc qword [rbp-16]
    jmp .loop
.end:
;; End of program

    mov rax, 0
    leave
    ret

section .rodata
title: db 'Maya kula morezo apalikeisona', 0
;; まマやヤ くクら゚ラ゚ もモれレぞゾ あアぱパれ゚レ゚けケいイそソなナ
;; I think it spelt this way

alphabet:
    db 'ETIANMSDRGUKWOHBLZFCP VX Q YJ 56 7   8 /+  ( 94=      3   2 10       :    ?     "  ;        ',39,'  -        .  )     ,'
