; ----------------------------------------------------------------------------------------
; Prints the Fibonacci sequence, up until the user's first argument. Runs on 64-bit Linux only.
; To assemble and run:
;
;     nasm -felf64 fib.asm && ld fib.o -o fib && ./fib <arg>
; ----------------------------------------------------------------------------------------

global _start

section .text
; Program entry point.
_start:
    pop rdi       ; Pops argc from the top of the stack, loads it into RDI.

    cmp rdi, 2
    jne .argc_err

    pop rsi       ; Pops argv[0] from the top of the stack, loads into RSI.
    pop rsi       ; Pops argv[1] from the top of the stack, loads into RSI.

    call get_len     ; Get string of length, fills RDX.
    call atoi        ; Convert to integer, fills RAX.
    mov r10, rax     ; Maximum range.

    xor r8, r8     ; Val0.
    xor r12, r12   ; Sum.
    mov r9, 1      ; Val1.

.fib:
    ; Print out Val0.
    mov rax, r8
    call itoa
    call add_newline
    call write

    mov r12, r8     ; Sum = Val0.
    add r12, r9     ; Sum = Val0 + Val1.

    mov r8, r9      ; Val0 = Val1.
    mov r9, r12     ; Val1 = Sum.

    cmp r8, r10     ; Check if Val0 has reached the upper limit.
    jg .finish

    jmp .fib

.finish:
    mov rdi, 0
    call exit

.argc_err:
    mov rdi, 2
    call exit

; Invokes the write system call.
; Parameters:
; RSI: Pointer to the first byte of the message.
; RDX: Number of bytes in the message.
write:
    mov rax, 1      ; System call.
    mov rdi, 1      ; File descriptor 1.
    syscall
    ret

; Invokes the exit system call.
; Parameters:
; RDI: Exit code to return.
exit:
    mov rax, 60     ; System call.
    syscall
    ret

; Retrieves the length of the string.
; Parameters:
; RSI: Pointer to the first byte of the string.
; Returns:
; RDX: Length of the string.
get_len:
    xor rdx, rdx               ; Counter.

.loop:
    cmp byte [rsi + rdx], 0    ; Check if is the null terminator.
    je .done                   ; If it is, we're done. Otherwise:
    inc rdx                    ; Increment counter.
    jmp .loop                  ; If not, jump to the label.

.done:
    ret

; Appends a newline to the end of the string.
; Parameters:
; RSI: Pointer to the first byte of the string.
; RDX: Length of the string.
add_newline:
    mov byte [rsi + rdx], 10
    inc rdx
    ret

; Converts a string of ASCII digits into an unsigned integer.
; Parameters:
; RSI: Pointer to string.
; RDX: Length of the string.
; Return values:
; RAX: Unsigned integer.
atoi:
    xor rax, rax                ; Stores result.
    xor rcx, rcx                ; Counts how many digits were processed.
    cmp byte [rsi + rdx-1], 10  ; Check if last character is a newline.
    jne .convert                ; If the last character was not a newline, continue to the .convert label.
    dec rdx

.convert:
    xor rbx, rbx                   ; Stores the converted integer digit value.
    movzx rbx, byte [rsi + rcx]    ; Moves one ASCII digit into the register.
    sub rbx, 48                    ; Converts the ASCII digit into a digit value.
    imul rax, 10                   ; Multiplies RAX with 10. Stores result in RAX.
    add rax, rbx                   ; Adds the digit value to the result.
    inc rcx                        ; Increment processed digits counter.
    cmp rcx, rdx                   ; Compare processed digits with total digits.
    jne .convert                   ; If not all digits were processed, jump back to repeat the steps.
    ret                            ; Return from the subroutine.

; Converts an unsigned integer of standard size to a string.
; Parameters:
; RAX: Unsigned integer.
; Return values:
; RSI: Pointer to resulting string.
; RDX: Length of the resulting string.
itoa:
    lea rsi, [rel output + 32] ; The address one byte past the 32-byte buffer
                               ; 'lea' means to Load Effective Address. Does not read the specified byte, but rather stores the address.
                               ; 'rel' means to retrieve the address relative to RIP, the instruction pointer.
    xor ecx, ecx  ; Will count how many digits were produced.
    mov rbx, 10   ; The divisor, 10.

.convert:         ; Labels starting with '.' are contained within the label above.
    xor edx, edx  ; Zero out RDX. This is to set the upper half of the dividend to zero.
    div rbx       ; Perform RDX:RAX (128-bit) / RBX, stores the remainder in RDX and the quotient into RAX.

    add dl, '0'   ; 'dl' is the lower 8-bit half of the RDX register. This turns the remainder into ASCII.
    dec rsi       ; Decrement the address by one byte.
    mov [rsi], dl ; Move into the byte at the address, the obtained ASCII character. The square brackets dereference the address.

    inc ecx       ; Increment the digits obtained counter.
    test rax, rax ; Tests if RAX is not equal to 0.
    jnz .convert  ; If RAX was not 0, jump back to repeat the steps.

    mov rdx, rcx  ; String length.
    ret

section .bss
output:
   resb 32
