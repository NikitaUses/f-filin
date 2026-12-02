.code16
.section .text
.global _start

_start:
    cli
    xorw %ax,%ax
    movw %ax,%ds
    movw %ax,%ss
    movw $0x7c00,%sp

    movw $0x0003,%ax
    int $0x10

    movw $0xb800,%ax
    movw %ax,%es

    xorw %bp,%bp
    movb $0,col
    sti

    movb $4,color
    movw $logo,%si
    call showlogo

shell:
    movb $7,color
    call newline

    movb $10,color
    movw $prompt,%si
    call puts

    xorw %di,%di
    xorw %bx,%bx
    movb $0,op
    movb $0,n1
    movb $0,n2
    movb $9,color

key:
    call cursor

    xorw %ax,%ax
    int $0x16

    cmpb $13,%al
    je calc

    cmpb $8,%al
    je backspace

    cmpb $'0',%al
    jb oper

    cmpb $'9',%al
    ja oper

    pushw %ax
    call putc
    popw %ax

    subb $'0',%al
    xorb %ah,%ah

    cmpb $0,op
    jne rightdigit

    imulw $10,%di,%di
    addw %ax,%di
    incb n1
    jmp key

rightdigit:
    imulw $10,%bx,%bx
    addw %ax,%bx
    incb n2
    jmp key

oper:
    cmpb $'+',%al
    je setop

    cmpb $'-',%al
    jne key

setop:
    cmpb $0,op
    jne key

    cmpb $0,n1
    je key

    movb %al,op
    call putc
    jmp key


# BACKSPACE
backspace:
    cmpb $0,n2
    jne bsright

    cmpb $0,op
    jne bsoperator

    cmpb $0,n1
    je key

    decb n1

    movw %di,%ax
    xorw %dx,%dx
    movw $10,%cx
    divw %cx
    movw %ax,%di

    jmp bserase

bsright:
    decb n2

    movw %bx,%ax
    xorw %dx,%dx
    movw $10,%cx
    divw %cx
    movw %ax,%bx

    jmp bserase

bsoperator:
    movb $0,op

bserase:
    subw $2,%bp
    decb col

    movb $' ',%es:(%bp)
    movb $7,%es:1(%bp)

    jmp key


# ВЫЧИСЛЕНИЕ
calc:
    movb $7,color
    call newline

    movw %di,%ax

    cmpb $'-',op
    je subtract

    addw %bx,%ax
    jmp result

subtract:
    subw %bx,%ax

result:
    call printnum
    jmp shell


# ВЫВОД СИМВОЛА
putc:
    cmpb $13,%al
    je putcr

    cmpb $10,%al
    je putlf

    movb %al,%es:(%bp)
    movb color,%al
    movb %al,%es:1(%bp)

    addw $2,%bp
    incb col
    ret

putcr:
    xorb %ah,%ah
    movb col,%al
    shlw $1,%ax
    subw %ax,%bp

    movb $0,col
    ret

putlf:
    addw $160,%bp
    ret


# ПЕРЕВОД СТРОКИ
newline:
    movb $13,%al
    call putc

    movb $10,%al
    jmp putc


# ВЫВОД СТРОКИ
puts:
    lodsb
    testb %al,%al
    jz putsdone

    call putc
    jmp puts

putsdone:
    ret


# УСТАНОВКА ПОЗИЦИИ КУРСОРА
cursor:
    pushw %ax
    pushw %bx
    pushw %cx
    pushw %dx

    movw %bp,%ax
    movb $160,%cl
    divb %cl

    movb %al,%dh
    movb col,%dl

    movb $9,%es:1(%bp)

    movb $2,%ah
    xorb %bh,%bh
    int $0x10

    popw %dx
    popw %cx
    popw %bx
    popw %ax
    ret


# ВЫВОД ЧИСЛА
printnum:
    testw %ax,%ax
    jns pnpos

    pushw %ax
    movb $'-',%al
    call putc
    popw %ax

    negw %ax

pnpos:
    xorw %cx,%cx
    movw $10,%si

pndiv:
    xorw %dx,%dx
    divw %si

    pushw %dx
    incw %cx

    testw %ax,%ax
    jnz pndiv

pnout:
    popw %ax
    addb $'0',%al
    call putc

    loop pnout
    ret


# КРАСНЫЙ ЛОГОТИП
showlogo:
    movb $5,%dh

lrow:
    movb $7,%dl

lbyte:
    lodsb
    movb %al,%ah
    movb $8,%cl

lbit:
    shrb $1,%ah

    movb $' ',%al
    jnc 1f

    movb $'*',%al

1:
    call putc
    loop lbit

    decb %dl
    jnz lbyte

    call newline

    decb %dh
    jnz lrow

    ret


# ДАННЫЕ ЛОГОТИПА
logo:
    .byte 0xfe,0x0c,0xe3,0x07,0xfc,0xfc,0x01
    .byte 0x06,0x0c,0x33,0x0c,0x86,0x0d,0x00
    .byte 0xfe,0x0c,0x33,0x0c,0x86,0xfd,0x01
    .byte 0xc0,0x98,0x31,0x0c,0x86,0x81,0x01
    .byte 0xfe,0xf0,0xe0,0x07,0xfc,0xfc,0x01

prompt:
    .asciz "SVO> "

color:
    .byte 7

op:
    .byte 0

n1:
    .byte 0

n2:
    .byte 0

col:
    .byte 0

.org 510
.word 0xaa55
