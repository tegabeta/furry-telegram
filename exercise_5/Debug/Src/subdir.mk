################################################################################
# Automatically-generated file. Do not edit!
# Toolchain: GNU Tools for STM32 (10.3-2021.10)
################################################################################

# Add inputs and outputs from these tool invocations to the build variables 
S_SRCS += \
../Src/board_a.s \
../Src/board_b.s \
../Src/board_c.s \
../Src/exercise_5_defines.s \
../Src/timer_defines.s 

C_SRCS += \
../Src/main.c \
../Src/syscalls.c \
../Src/sysmem.c 

OBJS += \
./Src/board_a.o \
./Src/board_b.o \
./Src/board_c.o \
./Src/exercise_5_defines.o \
./Src/main.o \
./Src/syscalls.o \
./Src/sysmem.o \
./Src/timer_defines.o 

S_DEPS += \
./Src/board_a.d \
./Src/board_b.d \
./Src/board_c.d \
./Src/exercise_5_defines.d \
./Src/timer_defines.d 

C_DEPS += \
./Src/main.d \
./Src/syscalls.d \
./Src/sysmem.d 


# Each subdirectory must supply rules for building sources it contributes
Src/%.o: ../Src/%.s Src/subdir.mk
	arm-none-eabi-gcc -mcpu=cortex-m4 -g3 -DDEBUG -c -x assembler-with-cpp -MMD -MP -MF"$(@:%.o=%.d)" -MT"$@" --specs=nano.specs -mfpu=fpv4-sp-d16 -mfloat-abi=hard -mthumb -o "$@" "$<"
Src/%.o Src/%.su: ../Src/%.c Src/subdir.mk
	arm-none-eabi-gcc "$<" -mcpu=cortex-m4 -std=gnu11 -g3 -DDEBUG -DSTM32F303VCTx -DSTM32 -DSTM32F3 -DSTM32F3DISCOVERY -c -I../Inc -O0 -ffunction-sections -fdata-sections -Wall -fstack-usage -MMD -MP -MF"$(@:%.o=%.d)" -MT"$@" --specs=nano.specs -mfpu=fpv4-sp-d16 -mfloat-abi=hard -mthumb -o "$@"

clean: clean-Src

clean-Src:
	-$(RM) ./Src/board_a.d ./Src/board_a.o ./Src/board_b.d ./Src/board_b.o ./Src/board_c.d ./Src/board_c.o ./Src/exercise_5_defines.d ./Src/exercise_5_defines.o ./Src/main.d ./Src/main.o ./Src/main.su ./Src/syscalls.d ./Src/syscalls.o ./Src/syscalls.su ./Src/sysmem.d ./Src/sysmem.o ./Src/sysmem.su ./Src/timer_defines.d ./Src/timer_defines.o

.PHONY: clean-Src

