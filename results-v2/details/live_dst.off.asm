live_dst.off:     file format elf64-x86-64


Disassembly of section .init:

Disassembly of section .plt:

Disassembly of section .bolt.org.text:

Disassembly of section .fini:

Disassembly of section .text:

00000000008003cc <kernel>:
  8003cc:	48 89 f8             	mov    %rdi,%rax
  8003cf:	41 b8 45 23 01 00    	mov    $0x12345,%r8d
  8003d5:	48 6b d0 03          	imul   $0x3,%rax,%rdx
  8003d9:	48 6b c2 05          	imul   $0x5,%rdx,%rax
  8003dd:	48 01 d0             	add    %rdx,%rax
  8003e0:	48 ff ce             	dec    %rsi
  8003e3:	75 f0                	jne    8003d5 <kernel+0x9>
  8003e5:	c3                   	ret
