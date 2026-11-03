;sum08.asm
;нахождение суммы двух байтов
indat	segment
	a db 01h
	b db 02h
indat	ends
outdat	segment
	s db ?
outdat	ends
code	segment
	assume cs:code, ds:indat, es:outdat
begin:	mov dx, indat
	mov ds, dx
	mov dx, outdat
	mov es, dx
	mov al, a
	add al, b
	mov s, al
	mov ax, 4c00h
	int 21h
code	ends
	end begin