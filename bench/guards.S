// Diamond with equal or conflicting definitions, followed by mode checks.
.text
.globl kernel
.type kernel,@function
.p2align 5
kernel:
 mov %rdi,%rax
 mov $0x12345,%r8d
.Lloop:
 test $1,%al
 jz .Leven
 mov $7,%ecx
 jmp .Ljoin
.Leven:
#if CASE == 15
 mov $8,%ecx
#else
 mov $7,%ecx
#endif
.Ljoin:
#if CASE == 11
 .rept 8
 cmp $7,%ecx
 jne .Lbad
 .endr
#elif CASE == 12
 mov %ecx,%edx
 cmp $7,%edx
 je .Lgood
 jmp .Lbad
#elif CASE == 13
 xor %edx,%edx
 test %edx,%edx
 jne .Lbad
#elif CASE == 14
 cmp $7,%ecx
 jne .Lbad
 sete %dl
 movzbl %dl,%edx
 add %rdx,%rax
#elif CASE == 15
 cmp $7,%ecx
 jne .Lbad
#elif CASE == 16
 mov %al,%cl
 cmp $7,%ecx
 jne .Lbad
#elif CASE == 17
 mov %rax,%rcx
 cmp $7,%ecx
 jne .Lbad
#elif CASE == 18
 mov $-3,%edx
 cmp $-3,%edx
 jne .Lbad
#else
#error Unknown guard test
#endif
.Lgood:
 add %r8,%rax
.Lnext:
 dec %rsi
 jne .Lloop
 ret
.Lbad:
 sub %r8,%rax
 jmp .Lnext
.size kernel,.-kernel
.section .note.GNU-stack,"",@progbits
