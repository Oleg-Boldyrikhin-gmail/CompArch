;gray2bin.asm
;converting from Gray code to common binary
data	segment
	dw ?
	gray db 10111010b
	bnry db ?
data	ends
code	segment
	assume cs:code, ds:data
begin:	mov dx, data
	mov ds, dx
	mov cx, 7
	mov al, gray
	mov bl, al
ccle:	shr bl, 1
	xor al, bl
	loop ccle
	mov bnry, al
	mov ax, 4c00h
	int 21h
code	ends
	end begin
