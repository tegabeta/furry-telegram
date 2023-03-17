.syntax unified
.thumb

.global board_c

.data

#include "exercise_5_defines.s"

.text

board_c:
	BL setup_UART
	BL setup_LEDS

	LDR R0, =UART5
	LDR R2, =GPIOE

	B rx_loop

rx_loop:
	LDR R1, [R0, USART_ISR] 	@ Load current UART5 interrupt status

	TST R1, 1 << UART_ORE | 1 << UART_FE	@ Test for frame error or overrun error
	BNE clear_errors			@ If either error triggered, go to clear

	TST R1, 1 << UART_RXNE 		@ Check a new byte is ready to be read
	BEQ rx_loop 				@ If no new byte is avaliable, restart loop - dont continue

	LDRB R3, [R0, USART_RDR]	@ Load the lowest byte from read data register

	LSR R4,#6					@ Apply mapping: Move MSB to LSB position
	LSL R3,#2					@ Bit-shift left (set MSB to align with North on board)
	ORR R3,R4 					@ Set new LSB to original MSB (or vice versa); achieving wrap around of otherwise lost bit
	STRB R3, [R2, #ODR + 1]		@ Store byte to LED output data register

	B get_next_byte

clear_errors:
	LDR R1, [R0, USART_ICR] 	@ Load current interrupt and clear status
	ORR R1, 1 << UART_ORECF | 1 << UART_FECF	@ Mask current value with overrun and frame error clear flags
	STR R1, [R0, USART_ICR] 	@ Store masked value to enact change

	B rx_loop					@ Return to beginning of recieve loop

get_next_byte:
	LDR R1, [R0, USART_RQR] 	@ Load current request register values
	ORR R1, 1 << UART_RXFRQ		@ Mask read data flush request bit; confirm new byte ready to read
	STR R1, [R0, USART_RQR]		@ Store masked request register value to enact change

	B rx_loop					@ Restart receiving loop

setup_UART:
	@ Enable GPIO clocks
	LDR R0, =RCC
	LDR R1, [R0, #AHBENR]		@ Load current value of	GPIOD_ABHENR
	MOV R2, 1 << IOPCEN | 1<< IOPDEN	@ Create mask to enable GPIOC and GPIOD (bits 19-20)
	ORR R1, R2					@ Apply mask to stored GPIOD_ABHENR value
	STR R1, [R0, #AHBENR]		@ Store masked value into GPIOD_ABHENR

	@ Set GPIO alternative functions
	MOV R1, 0x5					@ Create mask for alternate function (1010)
	LDR R0, =GPIOC
	STRB R1, [R0, AFRH + 2]		@ Store mask to bits 24-25 (PC12)
	LDR R0, =GPIOD
	STRB R1, [R0, AFRL + 1]		@ Store mask to bits 4-5 (PD2)

	@ Enable GPIO port high speeds
	LDR R1, =0x03000000			@ Create mask for high speed on PC12
	LDR R0, =GPIOC
	STR R1, [R0, OSPEEDR]		@ Store mask to bits 24-25 (PC12: UART5_TX)
	LDR R1, =0x00000300			@ Create mask for high speed on PD2
	LDR R0, =GPIOD
	STR R1, [R0, OSPEEDR]		@ Store mask to bits 4-5 (PD2: UART5_RX)

	@ Enable peripheral clock register
	LDR R0, =RCC
	LDR R1, [R0, #APB1ENR] 		@ Load the original value from register
	ORR R1, 1 << UART5_EN		@ Apply the bitmask to UART enable bit
	STR R1, [R0, #APB1ENR] 		@ Store masked value into enable peripheral clocks register

	@ Set PC12 and PD2 to alternative function mode (10)
	LDR R0, =GPIOC
	LDR R1, =0x02000000			@ Mask for PC12 alternate function mode
	STR R1, [R0, MODER]			@ Store mask to mode register
	LDR R0, =GPIOD
	LDR R1, =0x00000020			@ Mask for PD2 alternate function mode
	STR R1, [R0, MODER]			@ Store mask to mode register

	@ Set Baud rate
	LDR R0, =UART5				@ Set base address of the "UART5 setup" register
	LDR R1, =BAUD_VAL			@ Load manually calculated value
	STRH R1, [R0, #USART_BRR] 	@ Store value in low half-word

	@ Set USART control register 1 enable bits
	LDR R1, [R0, #USART_CR1] 	@ Load current value from the control register 1
	ORR R1, 1 << UART_TE | 1 << UART_RE | 1 << UART_UE 	@ Apply bitmask for enable bits listed to stored value
	ORR R1, 1 << UART_CMIE 		@ Apply bitmask for enable bits listed to stored value
	STR R1, [R0, #USART_CR1] 	@ Store masked value back in control register 1

	BX LR

setup_LEDS:
	@ Enable GPIOE clock
	LDR R0, =RCC
	LDR R1, [R0, #AHBENR]		@ Load current value of	GPIOE_ABHENR
	MOV R2, 1 << IOPEEN			@ Create mask to enable GPIOE (bit 21)
	ORR R1, R2					@ Apply mask to stored GPIOE_ABHENR value
	STR R1, [R0, #AHBENR]		@ Store masked value into GPIOE_ABHENR

	@ Set PE8-15 to output mode (01)
	LDR R0, =GPIOE
	LDR R2, =0x5555 			@ Sequence for output mode on all 8 LEDs
	STRH R2, [R0, #MODER + 2] 	@ Store value in high-halfword (pins 8-15)

	BX LR

stop_rx:

