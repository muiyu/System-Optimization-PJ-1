// System V AMD64: kernel(seed, iterations), iterations > 0
.text
.globl kernel
.type kernel,@function
.p2align 5
kernel:
 mov %rdi,%rax
 mov $0x12345,%r8d
.p2align 4
.Lloop:
#if CASE == 1
 imul $-7,%rax,%rdx
 imul $13,%rdx,%rdx
 add %r8,%rdx
 mov %rdx,%rax
#elif CASE == 2
 imul $65537,%eax,%eax
 imul $65539,%eax,%eax
 xor %r8d,%eax
#elif CASE == 3
 imul $11,%rax,%rax
 imul $17,%rax,%rax
 imul $19,%rax,%rax
 add %r8,%rax
#elif CASE == 4
 imul $-7,%rax,%rax
 imul $13,%rax,%rax
 seto %dl
 movzbl %dl,%edx
 add %rdx,%rax
#elif CASE == 5
 imul $65537,%rax,%rax
 imul $65539,%rax,%rax
 xor %r8,%rax
#elif CASE == 6
 imul $3,%rax,%rdx
 imul $5,%rdx,%rax
 add %rdx,%rax
#elif CASE == 7
 imul $3,%eax,%eax
 imul $5,%rax,%rax
 add %r8,%rax
#elif CASE == 8
 imul $3,%rax,%rax
 xor %r8,%rax
 imul $5,%rax,%rax
 add %r8,%rax
#elif CASE == 9
 imul $3,%rax,%rax
 imul $5,%r8,%rax
 add %r8,%rax
#elif CASE == 10
 imul $-128,%rax,%rax
 imul $1,%rax,%rax
 test %rax,%rax
 setz %dl
 movzbl %dl,%edx
 add %rdx,%rax
#else
#error missing case
#endif
 dec %rsi
 jne .Lloop
 ret
.size kernel,.-kernel
.section .note.GNU-stack,"",@progbits
