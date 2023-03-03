.syntax unified
.thumb

.global task_b

.data

.equ RCC,0x40021000			@ Resetting and clocks control register base address
.equ AHBENR,0x14			@ Port clock enable register offset

.equ GPIOE,0x48001000		@ GPIO port E register base address
.equ MODER,0x00				@ GPIO port mode register offset
.equ ODR,0x14				@ GPIO port output data register offset

.equ CHAR,0x6F				@ ASCII character in hex to represent ('o')

.text

task_b :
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

	@ Load and set char in LEDs
	LDRB R1,=CHAR
	LDRB R2,=CHAR

	@ Apply map: Reading CCW from N on the STM, the LEDs represent the ASCII encoding of the character in binary (achieved with left-bitshift with wrapping).
	LSR R2,#6				@ Move MSB to LSB position
	LSL R1,#2				@ Bit-shift left (set MSB to align with North on board)
	ORR R1,R2 				@ Set new LSB to original MSB (or vice versa); achieving wrap around of otherwise lost bit

	STRB R1,[R0,#ODR+1] 	@ Store char to highbyte of GPIOE_ODR
