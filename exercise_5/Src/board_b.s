.syntax unified
.thumb

.global board_b

.data

#include "exercise_5_defines.s"
#include "timer_defines.s"

delay_time: .word 0x1000			@ Delay time (in milliseconds)
PRESCALER_VALUE: .word 0x800, 0x1000, 0x2000

.equ ARR_VALUE, 0xffffff			@ Auto Reload Register Value | Delay Time
.equ BIT_MASK, 0x0000				@ Bit mask used to clear TIM_SR (rc_w0 bits)

.text

board_b:
	BL setup_UART5_rx
	BL setup_UART4_tx
	BL setup_LEDS
	LDR R5, =PRESCALER_VALUE
	BL setup_TIMER
	BL setup_BTTN
	B rx_loop

rx_loop:
	LDR R0, =UART5
	LDR R1, [R0, USART_ISR] 	@ Load current UART5 interrupt status

	TST R1, 1 << UART_ORE | 1 << UART_FE	@ Test for frame error or overrun error
	BNE clear_errors			@ If either error triggered, go to clear

	TST R1, 1 << UART_RXNE 		@ Check a new byte is ready to be read
	BEQ rx_loop 				@ If no new byte is avaliable, restart loop - dont continue

	LDRB R3, [R0, USART_RDR]	@ Load the lowest byte from read data register

	CMP R3, 0x00				@ If null recieved, stop rx
	BEQ done

	CMP R3, R7					@ If rx equal to last tx, don't tx
	BEQ get_next_byte

	LDRB R7, [R0, USART_RDR]	@ Store value if new byte

	LDR R0, =GPIOE
	STRB R3, [R0, #ODR + 1]		@ Store byte to LED output data register

	BL tx_byte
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

check_button_pressed:
	LDR R0, =GPIOA
	LDRB R4, [R0, #IDR] 		@ Load lowest byte from GPIOA_IDR
	ANDS R4, #0x01      		@ Bitmask bit 0 of GPIOA_IDR (byte 0 is user button)

	BEQ rx_loop					@ If not pressed, restart receiving loop

	ADD R5, #1					@ Increment pointer to prescaler (next value)
	BL setup_TIMER
	B rx_loop


tx_byte:
	LDR R0, =UART4
	LDR R1, [R0, USART_ISR] 	@ Load current UART interrupt status
	ANDS R1, 1 << UART_TXE 		@ Bitmask byte ready flag bit
	BEQ tx_byte 				@ Wait until byte ready to read flag raised

	BL setup_delay
	STRB R3, [R0, USART_TDR]	@ Store byte in transmit data register
	B get_next_byte

setup_delay:
	@ Load values for arithmetic into registers
	LDR R1, =delay_time			@ Load delay (ms) into R1
	LDR R1, [R1]
	LDR R2, [R5]				@ Load prescaler value into R2
	MOV R3, #0x8000				@ Load divisor constant into R3

	CMP R3, R2					@ Compare R3 and R2

	BGE greater_div				@ If Prescaler > Constant
	B lesser_div				@ Else

greater_div:
	UDIV R3, R3, R2				@ Store constant / prescaler in R3
	MUL R1, R1, R3				@ Multiply above result by delay time (ms) and store in R1

	MOV R3, #0x10				@ Load divisor constant into R3
	UDIV R1, R1, R3				@ Store adjusted delay time / constant in R1

	B delay

lesser_div:
	@ Reduce prescaler to be less than divisor (division by 10)
	MOV R4, #0x10				@ Load divisor constant into R4
	UDIV R2, R2, R4				@ Store prescaler / constant in R3

	UDIV R3, R3, R2				@ Store constant / new prescaler in R3
	MUL R1, R1, R3				@ Multiply above result by delay time (ms) and store in R1

	@ Increase final result to adjust to prior prescaler reduction (multiplication by 100)
	MOV R3, #0x100				@ Load divisor constant into R3
	UDIV R1, R1, R3				@ Store adjusted delay time / readjustment constant in R1

delay:
	LDR R0, =TIM2				@ Loads the base address for the timer

	@ Reset the counter
	MOV R8, 0x0 				@ Load 0 value into R8
	STR R8, [R0, TIM_CNT]		@ Store this to R0 (TIM2) + TIM_CNT (actual counter location offset)

	@ Enable Capture/Compare 1
	MOV R8, 1 << CC1E			@ Stores 1 in bit 0 for CC1E flag
	STR R8, [R0, TIM_CCER]		@ Store R2 in address R0 (RCC) + CCER (capture/compare enable register offset)
								@ ; enables capture/compare 1

	@ Clear TIM_SR flags
	LDR R8, =BIT_MASK			@ Loads bit_mask into R8
	STR R8, [R0, TIM_SR]		@ Clears TIM_SR flags by storing reset value bitmask

	@ Store scaled delay_time in TIM_CCR1
	STR R1, [R0, TIM_CCR1]		@ Store R1 in address R0 (RCC) + CCR1 (capture/compare register 1 offset)
 								@ ; sets capture/compare 1 value as delay time

delay_loop:
	LDR R6, [R0, TIM_SR]		@ Store TIM_SR flags in R6
	CMP R6, R8					@ Compare flags with 0 value in R8

	BLE delay_loop				@ If TIM_SR flags not raised, loop
	BX LR						@ Else, return to transmit char

setup_UART5_rx:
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

setup_UART4_tx:					@ PC10
	@ Set GPIO alternative function
	LDR R0, =GPIOC
	MOV R1, 0x5					@ Create mask for alternate function (1010)
	STRB R1, [R0, AFRH + 1]		@ Store mask to bits 8-11 (PC10)

	@ Enable GPIOC clock
	LDR R0,= RCC
	LDR R1, [R0, #AHBENR]		@ Load current value of	peripheral clock enable register
	MOV R2, 1 << IOPCEN			@ Create mask to enable GPIOC (bit 19)
	ORR R1, R2					@ Apply mask to stored value
	STR R1, [R0, #AHBENR]		@ Store masked value back into register

	@ Enable GPIO port high speed
	LDR R0, =GPIOC
	LDR R1, =0x00300000 		@ Create mask for high speed on bits 20-21 for PC10
	STR R1, [R0, OSPEEDR]		@ Store mask to output speed register

	@ Enable peripheral clock register
	LDR R0, =RCC
	LDR R1, [R0, #APB1ENR] 		@ Load the original value from register
	ORR R1, 1 << UART4_EN  		@ Apply the bitmask to bit 19 (UART4 enable)
	STR R1, [R0, #APB1ENR] 		@ Store masked value into enable peripheral clocks register

	@ Set PC10-11 to alternative function mode (10)
	LDR R0, =GPIOC
	LDR R1, =0x00200000			@ Mask for pins PC10 and PC11 alternate function mode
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

setup_TIMER:
	LDR R0, =RCC					@ Load the base address for the timer
	LDR R1, [R0, APB1ENR] 			@ Load R2 with R0 (RCC) + APB1ENR (peripheral clock control register offset)
	ORR R1, 1 << TIM2EN 			@ Set bitmask with TIM2EN offset, then set R2 = R2 | bitmask

	STR R1, [R0, APB1ENR] 			@ Store R2 in address R0 (RCC) + AHBENR; enables TIM2

	LDR R0, =TIM2					@ Loads the base address for the timer

	@ Set low auto-reload overflow value
	MOV R1, #ARR_VALUE 				@ Stores ARR Value in R1
	STR R1, [R0, TIM_ARR] 			@ Stores R1 (ARR) in R0 (TIM2) + TIM_ARR (auto-reload register offset)
									@ ; sets low auto-reload overflow value
	@ Enables counter
	MOV R1, 1 << CEN | 1 << ARPE	@ Store a 1 in bit zero for the CEN flag, and bit & for the ARPE flag
	STR R1, [R0, TIM_CR1] 			@ Store R1 (1) in R0 (TIM2) + TIM_CR1 (control register 1 register offset)
									@ ; enables counter

	@ Set the prescaler value
	LDR R1, [R5] 					@ Puts a prescaler in R1
	STR R1, [R0, TIM_PSC] 			@ Store R1 (prescaler) in R0 (TIM2) + TIM_PSC (prescaler register offset)
									@ ; sets the prescaler value
trigger_prescaler:
	LDR R0, =TIM2					@ Load R0 with TIM2 address
	LDRB R1, [R0, #TIM_EGR]			@ Load R2 with R0 (TIM2) + TIM_EGR (event generation register offset)
	ORR R1, 1 << UG 				@ Set bitmask with enable Update Generation offset, then set R2 = R2 | bitmask

	STRB R1, [R0, #TIM_EGR]			@ Store R2 in address R0 (TIM2) + TIM_EGR (event generation register offset)
									@ ; resets timer 2 clock
	BX LR 							@ Return

setup_BTTN:
	@ Enable GPIOE clock
	LDR R0, =RCC
	LDR R1, [R0, #AHBENR]		@ Load current value of	GPIOE_ABHENR
	MOV R2, 1 << IOPAEN			@ Create mask to enable GPIOE (bit 21)
	ORR R1, R2					@ Apply mask to stored GPIOE_ABHENR value
	STR R1, [R0, #AHBENR]		@ Store masked value into GPIOE_ABHENR

	LDR R0, =GPIOA
	LDRB R1, [R0, #MODER]		@ Store current mode configuration
	AND R1, #0b11111100			@ Mask user button (PA0) bits (0-1) to input mode (00)
	STRB R1, [R0, #MODER]		@ Store in mode register

	BX LR

done:
	LDR R0, =UART4
	LDR R1, [R0, USART_ISR] 		@ Load current UART interrupt status
	ANDS R1, 1 << UART_TXE 			@ Bitmask byte ready flag bit
	BEQ done 						@ Wait until byte ready to read flag raised

	LDR R5, =0x00					@ Blank LEDs before ending
	LDR R0, =GPIOE
	STRB R5, [R0, #ODR + 1]

	BL setup_delay					@ Transmit NULL before ending
	STRB R5, [R0, USART_TDR]		@ Store byte in transmit data register
