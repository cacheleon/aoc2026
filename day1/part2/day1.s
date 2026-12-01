.global _main
.text
.p2align 2

_main:
    sub sp, sp, #32
    stp x29, x30, [sp, #16]
    add x29, sp, #16

read_loop:
    adrp x0, fmt_in@PAGE
    add x0, x0, fmt_in@PAGEOFF

    add x1, sp, #8
    str x1, [sp]

    bl _scanf

    cmp w0, #1
    b.ne solve

    ldr w1, [sp, #8]

    cmp w1, #999
    b.hi error

    adrp x2, counts@PAGE
    add x2, x2, counts@PAGEOFF

    ldr w3, [x2, w1, uxtw #2] // w3 = *(int*)(x2 + w1 * 4); basically aka w3 = counts[w1];
    add w3, w3, #1
    str w3, [x2, w1, uxtw #2]

    b read_loop

solve:
    adrp x9, counts@PAGE
    add x9, x9, counts@PAGEOFF

    mov w12, #1  // product
    mov w13, #3  // remainin maxs

find_max:
    mov w10, #0  // curr idx
    mov w11, #-1  // max freq
    mov w14, #0  // max id

scan:
    ldr w15, [x9, w10, uxtw #2] // current_frequency = counts[i];

    cbz w15, next

    cmp w15, w11
    b.hs next

    mov w11, w15
    mov w14, w10

next:
    add w10, w10, #1

    cmp w10, #1000
    b.lt scan

    cmn w11, #1
    b.eq error

    mul w12, w12, w14

    str wzr, [x9, w14, uxtw #2] // remove from consideration

    subs w13, w13, #1
    b.ne find_max

    adrp x0, fmt_out@PAGE
    add x0, x0, fmt_out@PAGEOFF

    str x12, [sp]

    bl _printf

    mov w0, #0
    b finish

error:
    mov w0, #1

finish:
    ldp x29, x30, [sp, #16]
    add sp, sp, #32
    ret

.section __TEXT,__cstring,cstring_literals

fmt_in:
    .asciz "%d"

fmt_out:
    .asciz "%d\n"

.zerofill __DATA,__bss,counts,4000,4
