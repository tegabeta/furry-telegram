.syntax unified
.thumb

.global task_a

.data

.equ RCC,0x40021000			@ Resetting and clocks control register base address
.equ AHBENR,0x14			@ Port clock enable register offset

.equ GPIOE,0x48001000		@ GPIO port E register base address
.equ MODER,0x00				@ GPIO port mode register offset
.equ ODR,0x14				@ GPIO port output data register offset

.equ CCW,0					@ Enable counter-clockwise LED rotation
.equ LED_NUM,0x01			@ Number of rotating LEDs

.text

task_a :
	@ Enable GPIOE clock
	LDR R0,=RCC
	LDR R1,[R0,#AHBENR]		@ Load current value of	GPIOE_ABHENR
	MOV R2,1<<21			@ Create mask to enable GPIOE (bit 21)
	ORR R1,R2				@ Apply mask to stored GPIOE_ABHENR value
	STR R1,[R0,#AHBENR]		@ Store masked value into GPIOE_ABHENR

	@ Set PE8-15 to output mode (01)
	LDR R0,=GPIOE
	LDR R2,=0x5555 			@ Sequence for output mode on all 8 LEDs
	STRH R2,[R0,#MODER+2] 	@ Store value in high-halfword (pins 8-15)

	@ Load LED parameters
	LDR R1,=CCW				@ Load rotation direction
	LDR R2,=LED_NUM			@ Load number of LEDs to rotate
	LDR R3,=#0				@ Initialise R3 value to 0 (no LEDs rotating)

	@ Generate ODR value
add_led :
	CMP R2,#0				@ Add LED_NUM of 1s to R3 (by counting down from R2 to 0)
	BEQ loop				@ If equal, start rotating LEDs in loop

	LSL R3,#1				@ Bit-shift left
	ADD R3,#1				@ Insert next 1, eg: 0b0001 -> 0b0011

	SUB R2,#1				@ Decrement R2
	B add_led				@ Loop back to reperform check

	@ Display and generate new ODR value loop
loop :
	STRB R3,[R0,#ODR+1] 	@ Store value of R3 to highbyte of GPIOE_ODR

	BL delay				@ Delay before update LED configuration (so you can actually see LEDs change)

	LDRB R2,[R0,#ODR+1]		@ Store current ODR value
	CMP R1,#0				@ Check clockwise
	BNE ccw					@ If not equal, go to counter clockwise

	LSR R2,#7				@ Case clockwise: Move MSB to LSB position
	LSL R3,#1				@ Bit-shift R3 left (to enable next consecutive LED)

	B shift_done

ccw :
	LSL R2,#7				@ Case counter-clockwise: Move LSB to MSB position
	LSR R3,#1				@ Bit-shift R3 right (to enable next consecutive LED)

shift_done :
	ORR R3,R2 				@ Set new LSB to original MSB (or vice versa); achieving wrap around of otherwise lost bit
	B loop

	@ Delay function
delay :
	LDR R4,=#0x5FFFF		@ Set delay value

waiting :
	SUBS R4,0x01			@ Decrement delay value
	BNE waiting				@ Check if delay complete

	BX LR					@ Return after delay complete
