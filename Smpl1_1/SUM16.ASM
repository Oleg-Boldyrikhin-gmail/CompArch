;sum16.asm
;нахождение суммы двух слов
indat	segment
	a dw 01h
	b dw 02h
indat	ends
outdat	segment
	s dw ?
outdat	ends
code	segment
	assume cs:code, ds:indat, es:outdat
begin:	mov dx, indat
	mov ds, dx
	mov dx, outdat
	mov es, dx
	mov ax, a
	add ax, b
	mov s, ax
	mov ax, 4c00h
	int 21h
code	ends
	end begin