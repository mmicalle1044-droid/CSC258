.data
character:  .byte 0,0
box:        .byte 0,0
target:     .byte 0,0
win:        .string "...YOU WIN!!!\n"
ouch:       .string "OUCH!! \n"
timeout:    .string "TIMEOUT\n"
playa:      .string "Would you like to play again? (1 - Yes, 0 - No) \n"
huh:        .string "Huh? "
.globl main
.text

# I chose to implement the timer function which I've displayed on the 
# bottom of the LED array as a bar of red LEDs that turn black over 
# time. The code for the timer can be found from lines 230-279. The
# timer function serves to initialize the timer while updatetimer is
# used to increment through the LEDs. the function to poll the d-pad 
# (found at the very bottom) has also been alterred to intermittently 
# update the timer before returning to polling so that the player 
# can move simultaneously as the timer decreases. The timer is set to 
# dim an LED every five seconds, giving the user about thirty seconds 
# to complete the game before a TIMEOUT is issued.

main:  
    sw x0 0(s10)
    la a3 box
    la a6 box
    jal set
    la s0 target
    la a6 target
    jal set
ch_ching:
    la a5 character
    la a6 character
    jal set
    lbu s1 0(s0)
    lbu s2 4(s0)
    jal timer  
update:
    li t4 0x3B9AC9FF
    li t5 0

    li a1 0
    li a2 0
    li t6 8
    addi t3 t6 -1
    jal cinit
    
    li t3 0 #black box
    li t4 0x499602D2 #purple target
    li t5 0xEA60 #green guy
    jal ostuff
    
    jal win?
    
    j loopge
    
win?:
    sw ra 0(sp)
    addi sp sp -4
    lbu t0 0(a3)
    bne t0 s1 r2
    lbu t0 4(a3)
    bne t0 s2 r2
    la a0 win
    li a7 4
    ecall
    j playagain
    
loopge:
    jal pollDpad
    jal updatetimer
    li t1 4
    beq a0 t1 loopge
    li t1 1
    li t2 2
    li t3 3
    la a4 target
    beq a0 x0 up
    beq a0 t1 down
    beq a0 t2 left
    beq a0 t3 right
up:
    li t1 1
    lbu t0 4(a5)
    lbu t4 0(a4)
    beq t0 t1 bound
    lbu t1 0(a5)
    lbu t2 0(a3)
    lbu t3 4(a3)
    beq t1 t2 ub
    addi t0 t0 -1
    sb t0 4(a5)
    j update
ub:
    addi t6 t0 -1
    beq t6 t3 pum
    sb t6 4(a5)
    j update
pum:
    addi t6 t6 -1
    beq t6 x0 bound
    sb t3 4(a5)
    sb t6 4(a3)
    j update
down:
    li t1 6
    lbu t0 4(a5)
    lbu t4 0(a4)
    beq t0 t1 bound
    lbu t1 0(a5)
    lbu t2 0(a3)
    lbu t3 4(a3)
    beq t1 t2 db
    addi t0 t0 1
    sb t0 4(a5)
    j update
db:
    addi t6 t0 1
    beq t6 t3 pdm
    sb t6 4(a5)
    j update
pdm:
    li t1 7
    addi t6 t6 1
    beq t6 t1 bound
    sb t3 4(a5)
    sb t6 4(a3)
    j update
left:
    lbu t0 0(a5)
    beq t0 t1 bound
    lbu t1 4(a5)
    lbu t2 4(a3)
    lbu t3 0(a3)
    beq t1 t2 lb
    addi t0 t0 -1
    sb t0 0(a5)
    j update
lb:
    addi t6 t0 -1
    beq t6 t3 plm
    sb t6 0(a5)
    j update
plm:
    addi t6 t6 -1
    beq t6 x0 bound
    sb t3 0(a5)
    sb t6 0(a3)
    j update
right:
    li t1 6
    lbu t0 0(a5)
    beq t0 t1 bound
    lbu t1 4(a5)
    lbu t2 4(a3)
    lbu t3 0(a3)
    beq t1 t2 rb
    addi t0 t0 1
    sb t0 0(a5)
    j update
rb:
    addi t6 t0 1
    beq t6 t3 prm
    sb t6 0(a5)
    j update
prm:
    li t1 7
    addi t6 t6 1
    beq t6 t1 bound
    sb t3 0(a5)
    sb t6 0(a3)
    j update
bound:
    la a0 ouch
    li a7 4
    ecall
    j loopge
    

  
boxboo:
    li t2 6
    li t3 1
    lbu t0 0(a3)
    lbu t1 4(a3)
    beq t0 t3 c1
    beq t0 t2 c2
    beq t1 t3 c3c
    beq t1 t2 c3d
    jr ra
c1:
    beq t1 t3 c4
    beq t1 t2 c4
    j c3a
c2:
    beq t1 t3 c4
    beq t1 t2 c4
    j c3b
c3a:  #l
    addi t1 t1 1
    sb t0 0(s0)
    sb t1 4(s0)
    j ch_ching
c3b:  #r
    addi t1 t1 -1
    sb t0 0(s0)
    sb t1 4(s0)
    j ch_ching
c3c:  #t
    addi t0 t0 1
    sb t0 0(s0)
    sb t1 4(s0)
    j ch_ching
c3d:  #b
    addi t0 t0 -1
    sb t0 0(s0)
    sb t1 4(s0)
    j ch_ching
c4:
    sw ra 0(sp)
    addi sp sp -4
    jal set
    addi sp sp 4
    lw ra 0(sp)
    jr ra
    
    
    
updatetimer:
    sw ra 0(sp)
    sw a0 4(sp)
    addi sp sp -8
    li t4 5000
    li a7 30
    ecall
    lw t5 0(s10)
    sub t5 a0 t5
    bne t5 a0 nextge
    li t5 5001
nextge:
    bge t5 t4 tick
    addi sp sp 8
    lw ra 0(sp)
    lw a0 4(sp)
    jr ra
tick:
    sw a0 0(s10)
    li a0 0x000000
    mv a1 s11
    li a2 8
    jal setLED
    addi s11 s11 -1
    beq s11 x0 timeo
    addi sp sp 8
    lw ra 0(sp)
    lw a0 4(sp)
    jr ra
timeo:
    la a0 timeout
    li a7 4
    ecall 
    j playagain
    

    
timer:
    li s11 7
    sw ra 0(sp)
    addi sp sp -4
    li a0 0xdb0404
    li t2 6
    li a1 1
    li a2 8
meowww:
    jal setLED
    beq a1 t2 r2
    addi a1 a1 1
    j meowww
    
cinit:
    sw ra 0(sp)
    addi sp sp -4
    mv a0 t5
bah:
    jal setLED
    addi a1 a1 1
    bne a1 t6 bah
uy:
    addi a2 a2 1
    beq a2 t6 end
    li a1 0
    jal setLED
    beq a2 t3 last
    mv a0 t4
    addi a1 a1 1
    j baha
    bne a2 t6 bah
end:
    addi sp sp 4
    lw ra 0(sp)
    jr ra
baha:
    jal setLED
    addi a1 a1 1
    bne a1 t3 baha
guh:
    mv a0 t5
    j bah
last:
    addi a1 a1 1
    j bah
          
      
      
set:
    sw ra 0(sp)
    addi sp sp -4
    
    li a0 6
    jal rand
    addi a0 a0 1
    sb a0 0(a6)
    
    li a0 6
    jal rand
    addi a0 a0 1
    sb a0 4(a6)
    jal check0
r0:
    jal check1 
r1:
    jal check2
r2:
    addi sp sp 4
    lw ra 0(sp)
    jr ra
check0:
    bne a6 a3 r0
    sw ra 0(sp)
    addi sp sp -4
    jal boxboo
    addi sp sp 4
    lw ra 0(sp)
    jr ra
check1:
    bne a6 s0 r1
    sw ra 0(sp)
    addi sp sp -4
    lbu t0 0(a3)
    lbu t1 0(s0)
    lbu t2 4(a3)
    lbu a0 4(s0)
    beq t0 t1 check1a
    addi sp sp 4
    lw ra 0(sp)
    jr ra
check1a:
    bne t2 a0 r2
    jal set
    addi sp sp 4
    lw ra 0(sp)
    jr ra
check2:
    bne a6 a5 r2
    sw ra 0(sp)
    addi sp sp -4
    lbu t0 0(a3)
    lbu t1 0(a5)
    lbu t2 4(a3)
    lbu a0 4(a5)
    beq t0 t1 check2a
    j check2b
    addi sp sp 4
    lw ra 0(sp)
    jr ra
check2a:
    bne t2 a0 check2b
    jal set
    addi sp sp 4
    lw ra 0(sp)
    jr ra
check2b:
    lbu t0 0(s0)
    lbu t2 4(s0)
    beq t0 t1 check2c
    addi sp sp 4
    lw ra 0(sp)
    jr ra
check2c:
    bne t2 a0 r2
    jal set
    addi sp sp 4
    lw ra 0(sp)
    jr ra
    
    
    
ostuff:
    sw ra 0(sp)
    addi sp sp -4
    mv a1 s1
    mv a2 s2
    mv a0 t4
    jal setLED
    lbu a1 0(a3)
    lbu a2 4(a3)
    mv a0 t3
    jal setLED
    lbu a1 0(a5)
    lbu a2 4(a5)
    mv a0 t5
    jal setLED
    addi sp sp 4
    lw ra 0(sp)
    jr ra
    
exit:
    li a7 10
    ecall
    
playagain:
    la a0 playa
    li a7 4
    ecall
    jal readInt
    li t0 1
    beq a0 t0 main
    beq a0 x0 exit
    la a0 huh
    li a7 4
    ecall
    j playagain
    
# --- HELPER FUNCTIONS ---
# Feel free to use (or modify) them however you see fit
     
# Takes in a number in a0, and returns a (sort of) (okay no really) random 
# number from 0 to this number (exclusive)
rand:
    mv t0, a0
    li a7, 30
    ecall
    remu a0, a0, t0
    jr ra
    
# Takes in an RGB color in a0, an x-coordinate in a1, and a y-coordinate
# in a2. Then it sets the led at (x, y) to the given color.
setLED:
    li t1, LED_MATRIX_0_WIDTH
    mul t0, a2, t1
    add t0, t0, a1
    li t1, 4
    mul t0, t0, t1
    li t1, LED_MATRIX_0_BASE
    add t0, t1, t0
    sw a0, (0)t0
    jr ra
    
    
    
#
readInt:
    addi sp, sp, -12
    li a0, 0
    mv a1, sp
    li a2, 12
    li a7, 63
    ecall
    li a1, 1
    add a2, sp, a0
    addi a2, a2, -2
    mv a0, zero
parse:
    blt a2, sp, parseEnd
    lb a7, 0(a2)
    addi a7, a7, -48
    li a3, 9
    bltu a3, a7, error
    mul a7, a7, a1
    add a0, a0, a7
    li a3, 10
    mul a1, a1, a3
    addi a2, a2, -1
    j parse
parseEnd:
    addi sp, sp, 12
    ret

error:
    li a7, 93
    li a0, 1
    ecall


    
# Polls the d-pad input until a button is pressed, then returns a number
# representing the button that was pressed in a0.
# The possible return values are:
# 0: UP
# 1: DOWN
# 2: LEFT
# 3: RIGHT
pollDpad:
    mv a0, zero
    li t1, 4
pollLoop:
    bge a0, t1, pollLoopEnd
    li t2, D_PAD_0_BASE
    slli t3, a0, 2
    add t2, t2, t3
    lw t3, (0)t2
    bnez t3, pollRelease
    addi a0, a0, 1
    j pollLoop
pollLoopEnd:
    li a0 4
    jr ra
pollRelease:
    lw t3, (0)t2
    bnez t3, pollRelease
pollExit:
    jr ra
