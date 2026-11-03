;sum16.asm
;нахождение суммы двух двойных слов
;compile
;tasm
;tlink /3
.386
data	segment
	a dd 01h
	b dd 02h
	s dd ?
data	ends
code	segment use16
	assume cs:code, ds:data
begin:	mov dx, data
	mov ds, dx
	mov eax, a
	add eax, b
	mov s, eax
	mov ax, 4c00h
	int 21h
code	ends
	end begin