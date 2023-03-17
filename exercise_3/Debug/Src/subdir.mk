################################################################################
# Automatically-generated file. Do not edit!
# Toolchain: GNU Tools for STM32 (10.3-2021.10)
################################################################################

# Add inputs and outputs from these tool invocations to the build variables 
S_SRCS += \
../Src/exercise_3_defines.s \
../Src/task_a.s \
../Src/task_b.s \
../Src/task_d.s \
../Src/task_d_test.s 

C_SRCS += \
../Src/main.c \
../Src/syscalls.c \
../Src/sysmem.c 

OBJS += \
./Src/exercise_3_defines.o \
./Src/main.o \
./Src/syscalls.o \
./Src/sysmem.o \
./Src/task_a.o \
./Src/task_b.o \
./Src/task_d.o \
./Src/task_d_test.o 

S_DEPS += \
./Src/exercise_3_defines.d \
./Src/task_a.d \
./Src/task_b.d \
./Src/task_d.d \
./Src/task_d_test.d 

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
	-$(RM) ./Src/exercise_3_defines.d ./Src/exercise_3_defines.o ./Src/main.d ./Src/main.o ./Src/main.su ./Src/syscalls.d ./Src/syscalls.o ./Src/syscalls.su ./Src/sysmem.d ./Src/sysmem.o ./Src/sysmem.su ./Src/task_a.d ./Src/task_a.o ./Src/task_b.d ./Src/task_b.o ./Src/task_d.d ./Src/task_d.o ./Src/task_d_test.d ./Src/task_d_test.o

.PHONY: clean-Src

