NASM ?= nasm
MINGW_CC ?= x86_64-w64-mingw32-gcc

BUILD_DIR := build
SOURCE := src/triggergen.asm
OBJECT := $(BUILD_DIR)/triggergen.obj
TARGET := $(BUILD_DIR)/TriggerGen.exe

.PHONY: all clean

all: $(TARGET)

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

$(OBJECT): $(SOURCE) | $(BUILD_DIR)
	$(NASM) -f win64 -Wall -Werror -o $@ $<

$(TARGET): $(OBJECT)
	$(MINGW_CC) -nostdlib -mwindows \
		-Wl,--entry=WinMainCRTStartup \
		-Wl,--dynamicbase,--nxcompat \
		-o $@ $< -lkernel32 -luser32 -lshell32

clean:
	rm -f $(OBJECT) $(TARGET)
