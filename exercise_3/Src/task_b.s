.syntax unified
.thumb

.global task_b

.data

#include "exercise_3_defines.s"

.align
incoming_buffer: .space 62 	@Initialise space ??Why this size
incoming_counter: .byte 62

.text

@1. Set alternative function - GPIOx, AFRH (0x24) to 0101
@2. Enable GPIO port clock - RCC (0x40021000), AHEBNR (0x14), bit 17/18/…/21 to 1
@3. Enable GPIO port high speed - GPIOx, OSPEEDR (0x08) to 11
@4. Enable peripheral clock register - RCC (0x40021000), APB1ENR (0x1C), bit 19, to 1
@5. Set pin to alternative function mode - GPIOx, MODER (0x00) to 10
@6. Set Baud rate - USART (0x40004C00), BRR (0x0c) to:
@7. Set USART control register 1 (CR1) - USART (0x40004C00), CR1 (0x00), bits 15-0:
@8. Enable transmit and receive -  USART (0x40004C00), CR1 (0x00), bits 2 and 3 to 1
@9. Enable USART - USART (0x40004C00), CR1 (0x00), bit 0 to 1

task_b:
	BL setup
	B rx_loop

load_rx:
	LDR R6, =incoming_buffer	@ Load pointer to buffer
	LDR R7, =incoming_counter	@ Load pointer to buffer size
	LDRB R7, [R7]				@ Load value of buffer size
	MOV R8, #0x00				@ Initialise counter value

	B rx_loop					@ Begin recieving

rx_loop:

	LDR R0, =UART5

	LDR R1, [R0, USART_ISR] 	@ Load current UART5 interrupt status
	TST R1, 1 << UART_RXNE 		@ Check a new byte is ready to be read
	BEQ rx_loop 				@ If no new byte is avaliable, restart loop - dont continue

	LDR R1, [R0, USART_ISR] 	@ Load UART5 interrupt status
	TST R1, 1 << UART_ORE | 1 << UART_FE	@ Test for frame error or overrun error
	BNE clear_errors			@ If either error triggered, go to clear

	LDRB R3, [R0, USART_RDR]	@ Load the lowest byte from read data register

	@ Part C
	LDR R1, [R0, USART_ISR] 	@ Load UART5 interrupt status
	TST R5, 1 << UART_CMF		@ Test for character match flag (null char)
	BNE stop_rx					@ End if null char matched

	STRB R3, [R6, R8] 			@ Store the read value into the next unused byte
	ADD R8, #1					@ Increment to update where next read is stored

	CMP R7, R8					@ Check if counter has reached end
	BGT get_next_byte			@ If R8 > R7, retrieve next byte
	MOV R8, #0					@ Since counter done, reset

clear_errors:
	LDR R1, [R0, USART_ICR] 	@ Load current interrupt and clear status
	ORR R1, 1 << UART_ORECF | 1 << UART_FECF	@ Mask current value with overrun and frame error clear flags
	STR R1, [R0, USART_ICR] 	@ Store masked value to enact change

	B rx_loop					@ Return to beginning of recieve loop

get_next_byte:
	LDR R1, [R0, USART_RQR] 	@ Load current request register values
	ORR R1, 1 << UART_RXFRQ		@ Mask read data flush request bit; confirm new byte ready to read
	STR R1, [R0, USART_RQR]		@ Store masked request register value to enact change

	BGT rx_loop					@ Why GT?

setup:
	@ Set GPIO alternative functions
	MOV R1, 0x05				@ Create mask for alternate function (1010)
	LDR R0, =GPIOC
	STRB R1, [R0, AFRH + 2]		@ Store mask to bits 24-25 (PC12)
	LDR R0, =GPIOD
	STRB R1, [R0, AFRL + 1]		@ Store mask to bits 4-5 (PD2)

	@ Enable GPIO clocks
	LDR R0, =RCC
	LDR R1, [R0, #AHBENR]		@ Load current value of	GPIOD_ABHENR
	MOV R2, 1 << IOPCEN | 1<< IOPCEN	@ Create mask to enable GPIOC and GPIOD (bits 19-20)
	ORR R1, R2					@ Apply mask to stored GPIOD_ABHENR value
	STR R1, [R0, #AHBENR]		@ Store masked value into GPIOD_ABHENR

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
	ORR R1, 1 << UART5_EN		@ Apply the bitmask to bit 19 (UART4EN enable)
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

stop_rx:

