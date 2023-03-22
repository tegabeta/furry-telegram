.syntax unified
.thumb

@ Clock setting register (base address and offsets)
.equ RCC, 0x40021000	@ base register for resetting and clock settings


@ GPIO register offsets
.equ AHBENR, 0x14 	@ register offset for peripheral clock enable
.equ APB1ENR, 0x1C 	@ register offset for enabling peripherals on bus 1
.equ APB2ENR, 0x18 	@ register offset for enabling peripherals on bus 2

.equ MODER, 0x00	@ register offset for setting the port mode (in/out/etc)
.equ IDR, 0x10		@ GPIO input register
.equ ODR, 0x14		@ GPIO output register


@ bit positions for enabling GPIO in AHBENR
.equ GPIOA_ENABLE, 17	@ Bit 17 = Port A Clock enable
.equ GPIOC_ENABLE, 19	@ Bit 19 = Port C Clock enable
.equ GPIOE_ENABLE, 21	@ Bit 21 = Port E Clock enable


@ base addresses for GPIO Ports
.equ GPIOA, 0x48000000	@ Port A base address (Button is on PA0)
.equ GPIOC, 0x48000800	@ Port C base address
.equ GPIOE, 0x48001000	@ Port E base address (LEDs are on PE[15:8])


@ timer defined values
.equ TIM2, 0x40000000	@ general purpose timer 2 (TIM2) base address
.equ TIM3, 0x40000400	@ general purpose timer 3 (TIM3) base address
.equ TIM4, 0x40000800	@ general purpose timer 4 (TIM4) base address

@ other timer bit locations
.equ TIM2EN, 0
.equ UG, 0
.equ CEN, 0
.equ CC1E, 0
.equ DIR, 4
.equ ARPE, 7

@ offsets for TIM2, TIM3, and TIM4
.equ TIM_CR1, 0x00		@ register offset for timer control registers
.equ TIM_CCMR1, 0x18  	@ register offset for comparing capture settings
.equ TIM_CNT, 0x24  	@ register offset for the actual counter location
.equ TIM_ARR, 0x2C  	@ register offset for the auto-reload
.equ TIM_PSC, 0x28  	@ register offset for the prescaler
.equ TIM_CCER, 0x20 	@ register offset for output/capture
.equ TIM_CCR1, 0x34 	@ register offset for capture/compare of channel 1
.equ TIM_SR, 0x10 		@ register offset for status of the timer
.equ TIM_DIER, 0x0C 	@ register offset for interrupts
.equ TIM_EGR, 0x14		@ register offset for event generation register
