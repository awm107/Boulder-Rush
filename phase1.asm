;-----------------------Done by Haleema Haq(21L-5183) and Asad Waqar(21L-5236) BSCS Spring 2023 COAL Section 4L
;-------------------Phase 1 
[org 0x0100]
jmp start

filename: 	db 20
			db 0
			times 20 db 0
file: db 'wall.txt',0			
err1_: db 'file not present',0
err2_: db 'file size is not sufficient',0
input: db 'enter file name : ',0
str1: db 'boulder dash --- NUCES addition',0
move: db 'move: arrow keys',0
quit: db 'quit: esc',0
score: db 'score: ',0
level: db 'level: ',0
score_: db 0
level_: db 1
data: times 2000 db '0'
exit_: db 'game exited',0
r_row: db 0
r_col: db 0
boundary: times 80 db '=',0
RLboundary: times 20 db '|', 0
;--------------------------------------------------------
clr_scr:

	push ax
	push di
	push cx
	
	mov ax,0xb800
	mov es,ax

	mov cx,2000
	mov di,0
	mov ax,0x0720
	
	rep stosw

	pop cx
	pop di
	pop ax
	
	ret
;-------------------------------------------------
PrintBorder:	push bp
		mov bp, sp
		push ax
		push cx
		push es
		push di
		mov ax, 0xb800
		mov es, ax 		; point es to video base

		mov al, 80 		; load al with columns per row
		mul byte [bp+12] 	; multiply with row number
		add ax, [bp+10] 	; add col
		shl ax, 1 		; turn into byte offset
		mov di, ax 		; point di to required location
		mov ah, [bp+4] 		; load attribute in ah
		mov cx, [bp+6]		; right col
		sub cx, [bp+10]		; subtracted with left col

topLine:	mov al, 0xDB 		; ASCII of '-'
		mov [es:di], ax 	; show this char on screen
		add di, 2 		; move to next screen location 
		loop topLine		; repeat the operation cx times

		mov cx, [bp+8]
		sub cx, [bp+12]		; subtract top row with bottom row
		;add di, 160

rightLine:	mov al, 0xDB 		; ASCII of '|'
		mov [es:di], ax 	; show this char on screen
		add di, 160 		; move to next screen location 	
		loop rightLine		; repeat the operation cx times
		
		mov cx, [bp+6]
		sub cx, [bp+10]
		sub di, 2

bottomLine:	mov al, 0xDB 		; ASCII of '-' is 2d
		mov [es:di], ax 	; show this char on screen
		sub di, 2 		; move to next screen location 
		loop bottomLine		; repeat the operation cx times

		mov cx, [bp+8]
		sub cx, [bp+12]
		;sub di, 160

leftLine:	mov al, 0xDB 		; ASCII of '|' is 7c
		mov [es:di], ax 	; show this char on screen
		sub di, 160 		; move to next screen location 		
		loop leftLine		; repeat the operation cx times

		pop di
		pop es
		pop cx
		pop ax
		pop bp
		ret 10
;--------------------------------------------------
printstr:
	push bp
	mov bp,sp
	pusha
	
	mov ah,0x13		;video
	mov dx,[bp+4]	;cursor position
	mov al,dl
	mov bh,0
	mov bl,7
	mov dx,[bp+6]	;row,column
	mov cx,[bp+8]	;length of string
	push cs
	pop es
	mov bp,[bp+10]	;message
	int 0x10
	
	popa
	pop bp
	ret 8
	;-------------------------------------------------
printstr1:
	push bp
	mov bp,sp
	pusha
	
	mov ah,0x13
	mov dx,[bp+4]	;cursor position
	mov al,dl
	mov bh,0
	mov bl,4
	mov dx,[bp+6]	;row,column
	mov cx,[bp+8]	;length of string
	push ds
	pop es
	mov bp,[bp+10]	;message
	int 0x10
	
	popa
	pop bp
	ret 8
;---------------------------------------------	
err1:
	push err1_		;error message 1
	mov ax,16		;length
	push ax
	mov ax,0x0aba	;row column
	push ax
	mov ax,1		;cursor position
	push ax
	call printstr
	jmp terminate	;end program
;--------------------------------------------
err2:
	push err2_		;error message 2
	mov ax,27		;length
	push ax
	mov ax,0x0aba	;row column
	push ax
	mov ax,1		;cursor position
	push ax
	call printstr
	jmp terminate	;end program
;---------------------------------------------
start:
	
	call clr_scr

;---------------------------------------------
input_:
	push input		;input message
	mov ax,18		;size
	push ax
	mov ax,0x0aba	;row column
	push ax
	mov ax,1		;cursor position
	push ax
	call printstr
	
	
	;input filename
	mov ah, 0ah			;service to take input
	mov dx,filename		;the string will be placed at the location of filename
	int 21h
;---------------------------------------------
	; checking if file exists or if there are size issues
	check_file:
		mov bh,0
		mov bl,[filename+1]
		add bl,2
		mov byte[filename+bx],0
		mov dx,filename+2	; file to be opened
		mov al,0		; read-only mode
		mov ah,3dh		; DOS function to open file
		int 21h		
		; if there is an error opening the file, jump to error 1
		jc err1

		mov cx,1600		; no of bytes to read
		mov bx,ax		; file handler in bx
		mov ah,3fh		; DOS function to get file size
		mov dx,data
		int 21h
		; if there is an error getting the file size or file size is not sufficient, jump to error 2
		jc err1
		cmp ax,1600
		jl err2

		; close file
		mov ah,3eh			; function for file closing
		mov bx,ax			; moving file handler in bx
		int 21h
		
	;------------------------------------------------------	
	;print boulder dash nuces addition	
	push str1		;input message
	mov ax,31		;size
	push ax
	mov ax,0x0015	;row column
	push ax
	mov ax,1		;cursor position
	push ax
	call printstr
	
	;print move: arrow keystroke
	push move		;input message
	mov ax,16		;size
	push ax
	mov ax,0x0100	;row column
	push ax
	mov ax,1		;cursor position
	push ax
	call printstr
	
	;print quit:esc
	push quit		;input message
	mov ax,9		;size
	push ax
	mov ax,0x0145	;row column
	push ax
	mov ax,1		;cursor position
	push ax
	call printstr
	
	;print level
	push level
	mov ax,7		;size
	push ax
	mov ax,0x1845	;row column
	push ax
	mov ax,1		;cursor position
	push ax
	call printstr
	
	;print score
	push score
	mov ax,7 		;size
	push ax
	mov ax,0x1800	;row column
	push ax
	mov ax,1		;cursor position
	push ax
	call printstr
	
;-------------------------------------------------------
;print boundary	
	push boundary
	mov ax,80 		;size
	push ax
	mov ax,0x2300	;row column
	push ax
	mov ax,1		;cursor position
	push ax
	call printstr1
	
	push boundary
	mov ax,80 		;size
	push ax
	mov ax,0x0300	;row column
	push ax
	mov ax,1		;cursor position
	push ax
	;call printstr1
;----------------------------------------------------------------
;again opening file
		
		mov bh,0
		mov bl,[filename+1]
		add bl,2
		mov byte[filename+bx],0
		mov dx, filename+2
		mov al, 0
		mov ah, 3dh
		int 21h
		
;hide cursor		
mov ah, 01h     ; set function to change cursor shape
mov cx, 2607h   ; set cursor shape to invisible
int 10h         ; call interrupt 10h


;read the file into the data block we have created
mov ah, 3fh
mov bx, ax
mov dx, data
mov cx, 1600
int 21h

;print the characters in the data block
mov ah, 02h    ;set cursor position
mov bh, 0
mov dh, 0
mov dl, 0
int 10h

mov si, data    ;address of our data
mov cx, 1600    ;no. of bytes of data
;to set cursor position	
; AH = 2
; DH = Row
; DL = Column
; BH = Page number
	mov ah,0x02
	mov dh,3
	mov dl,-1
	mov bh,0
	int 10h
check:
cmp byte[si], 'x'
je print_dirt

cmp byte[si], 'R'
je print_rockford

cmp byte[si], 'T'
je print_target

cmp byte[si], 'W'
je print_wall

cmp byte[si], 'B'
je print_boulder

cmp byte[si], 'D'
je print_diamond

;jump to next character if none of the above cases matched
jmp nextchar
cld
print_dirt:
mov ah, 09h        ; function code for displaying a character
mov al, 0xb1        ; ASCII code for character to be displayed
mov bh, 0         ; background color (black)
mov bl, 0x7         ; foreground color (red)
int 10h
jmp nextchar

print_rockford:

pusha
mov ah,0x03		;service that returs the row n col of cursor
mov bh,0		;pg no
int 10h
mov [r_row],dh	;row
mov [r_col],dl	;col
popa

mov ah, 09h        ; function code for displaying a character
mov al, 0x02        ; ASCII code for character to be displayed
mov bh, 0         ; background color (black)
mov bl, 0xf       ; foreground color 
int 10h

jmp nextchar

print_target:
mov ah, 09h        ; function code for displaying a character
mov al, 0x7f        ; ASCII code for character to be displayed
mov bh, 0         ; background color (black)
mov bl, 0x3       ; foreground color 
int 10h
jmp nextchar

print_wall:
mov ah, 09h        ; function code for displaying a character
mov al, 0xdb        ; ASCII code for character to be displayed
mov bh, 0         ; background color (black)
mov bl, 0x4        ; foreground color 
int 10h
jmp nextchar

print_boulder:
mov ah, 09h        ; function code for displaying a character
mov al, 0x09        ; ASCII code for character to be displayed
mov bh, 0         ; background color (black)
mov bl, 0x6        ; foreground color 
int 10h
jmp nextchar

print_diamond:
mov ah, 09h        ; function code for displaying a character
mov al, 0x04        ; ASCII code for character to be displayed
mov bh, 0         ; background color (black)
mov bl, 0xe        ; foreground color 
int 10h
jmp nextchar

nextchar:
inc si
dec cx
jg check

;print boundary	
	push boundary
	mov ax,80 		;size
	push ax
	mov ax,0x2300	;row column
	push ax
	mov ax,1		;cursor position
	push ax
	call printstr1
;--------------------------------------------------
mov ax, 2;--------> top row [bp+12]
	push ax
	mov ax, 0;-------> left col [bp+10]
	push ax
	mov ax, 23;-------> bottom row[bp+8]
	push ax
	mov ax, 80;--------> right col [bp+6]
	push ax
	mov ax, 0x14;------> red on blue
	push ax;---------> push attribute [bp+4]
	call PrintBorder
;-----------------------------------------------------
;close the file
mov bx, ax
mov ah, 3eh
int 21h
;------------------------------------------------

getkey:
mov ah,0	;service 0 ....get keystroke
int 0x16	;bios keyboard service

cmp ah,1	;is esc pressed
je exit

jmp getkey

;-----------------------------------------------------
exit:
	call clr_scr
	
	push exit_		;error message 1
	mov ax,11		;length
	push ax
	mov ax,0x0aba	;row column
	push ax
	mov ax,1		;cursor position
	push ax
	call printstr
	
;-----------------------------------------------------
terminate:
	mov ax,0x4c00
	int 21h
