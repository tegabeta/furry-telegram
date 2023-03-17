.syntax unified
.thumb

.global task_d

.data

#include "exercise_3_defines.s"

.align
tx_buffer: .space 64 			@ Initialise buffer ??Why this size
tx_buffer_size: .byte 63		@ Set buffer size (space-1, leaving room for null char)

.text

task_d:
	BL setup_uart4_rx
	BL setup_uart5_tx
	B rx_loop

setup_uart4_rx:					@ PC11
	@ Set GPIOC alternative function
	LDR R0, =GPIOC
	MOV R1, 0x5					@ Create mask for alternate function (1010)
	STRB R1, [R0, AFRH + 1]		@ Store mask to bits 20-23 (PC10-11)

	@ Enable GPIOC clock
	LDR R0,= RCC
	LDR R1, [R0, #AHBENR]		@ Load current value of	peripheral clock enable register
	MOV R2, 1 << IOPCEN			@ Create mask to enable GPIOC (bit 19)
	ORR R1, R2					@ Apply mask to stored value
	STR R1, [R0, #AHBENR]		@ Store masked value back into register

	@ Enable GPIO port high speed
	LDR R0, =GPIOC
	LDR R1, =0x00C00000 		@ Create mask for high speed on bits 22-23 for PC11
	STR R1, [R0, OSPEEDR]		@ Store mask to output speed register

	@ Enable peripheral clock register
	LDR R0, =RCC
	LDR R1, [R0, #APB1ENR] 		@ Load the original value from register
	ORR R1, 1 << UART4_EN  		@ Apply the bitmask to bit 19 (UART4 enable)
	STR R1, [R0, #APB1ENR] 		@ Store masked value into enable peripheral clocks register

	@ Set PC10-11 to alternative function mode (10)
	LDR R0, =GPIOC
	LDR R1, =0x00800000			@ Mask for pins PC10 and PC11 alternate function mode
	STR R1, [R0, MODER]			@ Store mask to mode register

	@ Set Baud rate
	LDR R0, =UART4
	LDR R1, =BAUD_VAL			@ Load manually calculated value
	STRH R1, [R0, #USART_BRR] 	@ Store value in low half-word

	@ Set USART control register 1 enable bits
	LDR R1, [R0, #USART_CR1] 	@ Load current value from the control register 1
	ORR R1, 1 << UART_TE | 1 << UART_RE | 1 << UART_UE @ Apply bitmask for enable bits listed to stored value
	STR R1, [R0, #USART_CR1] 	@ Store masked value back in control register 1

	BX LR

setup_uart5_tx:					@ PC12
	@ Set GPIOC alternative function
	MOV R1, 0x05				@ Create mask for alternate function (1010)
	LDR R0, =GPIOC
	STRB R1, [R0, AFRH + 2]		@ Store mask to bits 24-25 (PC12)

	@ Enable GPIOC clock
	LDR R0, =RCC
	LDR R1, [R0,#AHBENR]		@ Load current value of	peripheral clock enable register
	MOV R2, 1 << IOPCEN			@ Create mask to enable GPIOC (bit 19)
	ORR R1, R2					@ Apply mask to stored  value
	STR R1, [R0,#AHBENR]		@ Store masked value into register

	@ Enable GPIOC port high speeds
	LDR R1, =0x03000000			@ Create mask for high speed on PC12
	LDR R0, =GPIOC
	STR R1, [R0,OSPEEDR]		@ Store mask to bits 24-25 (PC12: UART5_TX)

	@ Enable peripheral clock register
	LDR R0, =RCC
	LDR R1, [R0, #APB1ENR] 		@ Load the original value from register
	ORR R1, 1 << UART5_EN		@ Apply the bitmask to bit 20 (UART5EN enable)
	STR R1, [R0, #APB1ENR] 		@ Store masked value into enable peripheral clocks register

	@ Set PC12 and PD2 to alternative function mode (10)
	LDR R0, =GPIOC
	LDR R1, =0x02000000			@ Mask for PC12 alternate function mode
	STR R1, [R0,MODER]			@ Store mask to mode register

	@ Set Baud rate
	LDR R0, =UART5				@ Set base address of the "UART5 setup" register
	LDR R1, =BAUD_VAL			@ Load manually calculated value
	STRH R1, [R0, #USART_BRR] 	@ Store value in low half-word

	@ Set USART control register 1 enable bits
	LDR R1, [R0, #USART_CR1] 	@ Load current value from the control register 1
	ORR R1, 1 << UART_TE | 1 << UART_RE | 1 << UART_UE 	@ Apply bitmask for enable bits listed to stored value
	ORR R1, 1 << UART_CMIE 	@ Apply bitmask for enable bits listed to stored value
	STR R1, [R0, #USART_CR1] 	@ Store masked value back in control register 1

	BX LR

rx_loop:
	LDR R0, =UART4

	LDR R1, [R0, USART_ISR] 	@ Load UART interrupt status
	TST R1, 1 << UART_ORE | 1 << UART_FE	@ Test for frame error or overrun error
	BNE clear_errors			@ If either error triggered, go to clear

	TST R1, 1 << UART_RXNE 		@ Check a new byte is ready to be read
	BEQ rx_loop 				@ If no new byte is avaliable, restart loop - dont continue

	LDRB R3, [R0, USART_RDR]	@ Load the lowest byte from read data register
	BL forward_byte				@ Foward byte to PC12 (UART5)

	B rx_loop

clear_errors:
	LDR R1, [R0, USART_ICR] 	@ Load current interrupt and clear status
	ORR R1, 1 << UART_ORECF | 1 << UART_FECF	@ Mask current value with overrun and frame error clear flags
	STR R1, [R0, USART_ICR] 	@ Store masked value to enact change

	B rx_loop					@ Return to wait on byte

get_next_byte:
	LDR R1, [R0, USART_RQR] 	@ Load current request register values
	ORR R1, 1 << UART_RXFRQ		@ Mask read data flush request bit; confirm new byte ready to read
	STR R1, [R0, USART_RQR]		@ Store masked request register value to enact change

	B rx_loop					@ Why GT?

forward_byte:
	LDR R0, =UART5

	LDR R1, [R0, USART_ISR] 	@ Load current UART5 interrupt status
	ANDS R1, 1 << UART_TXE 		@ Bitmask byte ready flag bit
	BEQ forward_byte 			@ Wait until byte ready to read flag raised

	STRB R3, [R1, USART_TDR]	@ Store byte in transmit data register
	B rx_loop					@ Listen for next byte
