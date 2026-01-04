LIST p=16f877a ;PIC16F877 device is selected.
INCLUDE "p16f877a.inc" ;assume this line as adding library of MCU.
__CONFIG h'3F31' ;configuration bits are assigned.

    ; ------------------------
    ; Efe Burak Östündag
    ; 25 Dec 2025
    ; efe.ostundag@gmail.com
    ; ------------------------
    
    ; Program Memory
    ; [0x400 - 0x500]  (256 byte)
    
    ; Memory Management
    ; [140h - 160h] claimed
    
    ; PORT Management
    ; PORTD - AN1
    
    #define LCD_PORT PORTD
    #define LCD_TRIS TRISD
    #define LCD_RW 1
    #define LCD_RS 2
    #define LCD_EN 3
    #define CLOCK_MHZ 8
    
    
   CBLOCK 0x140
   temprature_raw
   pressure_raw
   light_intensity_raw 
   temprature_H
   temprature_L
   pressure_H
   pressure_L
   light_intensity_H
   light_intensity_M
   light_intensity_L
   curtain_H
   curtain_L
   delay_j0
   delay_j1
   delay_j2
   CMD_TEMP
   RS_STATUS
   WREG
   delay_50
   TEMP
   CHAR_H
   CHAR_L
   LCD_TEMP
   RS_VAL
   N_TEMP
   ENDC
   
   ; number Struct
   ; X_H                    X_L
   ; xxxx xxxx - xxxx xxxx
   ; sing     A             B .     C  
   ; like 12.3 or 05.2
   ; as much as i understand there are no 2 point decimal needed
   
   
   ; LCD LOGIC
   ;
   ; RW -> GND only write operations.
   ; RD2 -> RS  0 for commands 1 for data
   ; RD3 -> EN  clock like
   ; RD4 - RD7 -> data lines portd dddd xxxx
   
  
ORG 0x0
GOTO INIT_DISPLAY
  
ORG 0x400
INIT_DISPLAY:
    CALL INIT_VALS
    ;init
    BANKSEL LCD_TRIS
    CLRF LCD_TRIS
    
   BANKSEL LCD_PORT
   CLRF LCD_PORT
   
   ;20 ms lcd internal init waiting
   MOVLW d'100'
   CALL DELAY
   
   ;wake up 8 bit pulses
   BANKSEL LCD_PORT
   MOVLW 0x30
   MOVWF LCD_PORT
   
   CALL PULSE_EN
   MOVLW d'5'
   CALL DELAY
   
   CALL PULSE_EN
   CALL DELAY_50US
   
   CALL PULSE_EN
   CALL DELAY_50US   
   
   ;switch to 4 bit pulse
   BANKSEL LCD_PORT
   MOVLW 0x20
   MOVWF LCD_PORT
   CALL PULSE_EN
   CALL DELAY_50US
   
   ; send them 2 nibbles using send_cmd
   ; 4 bit 2 line 4 x 8 font set
   MOVLW 0x28
   CALL SEND_CMD
   
   ; display on cursor off
   MOVLW 0x0C
   CALL SEND_CMD
   
DISPLAY_NEXT_FRAME:
    BANKSEL LCD_PORT
   ; clear display
   MOVLW 0x01
   CALL SEND_CMD
   MOVLW d'2'
   CALL DELAY
   
   MOVLW   0x80            ; Line 1, Col 1
   CALL    SEND_CMD
   
   ; inc mode cursor
   MOVLW 0x06
   CALL SEND_CMD
   
   ;print A
   ;MOVLW A'0'
   ;CALL SEND_DATA
   
   BANKSEL temprature_H
   BTFSC temprature_H, 5 ; bit 5 is sign 0 is postiive 1 is negative
   GOTO NEGATIVE
POSITIVE:
    MOVLW A'+'
    GOTO SIGN_END
NEGATIVE:
    MOVLW A'-'
SIGN_END:    
   CALL SEND_DATA
    
   BANKSEL temprature_H
   MOVF temprature_H, W
   ANDLW 0x0F
   ADDLW A'0' ; num to ascii
   CALL SEND_DATA
   
   BANKSEL temprature_L
   MOVF temprature_L, W
   ANDLW 0xF0
   MOVWF TEMP
   SWAPF TEMP, W
   ADDLW A'0' ; num to ascii
   CALL SEND_DATA
   
   MOVLW A'.'
   CALL SEND_DATA
   
   BANKSEL temprature_L
   MOVF temprature_L, W
   ANDLW 0x0F
   ADDLW A'0' ; num to ascii
   CALL SEND_DATA
   
   MOVLW 0xDF
   CALL SEND_DATA
   
   MOVLW A'C'
   CALL SEND_DATA
 
   MOVLW A' '
   CALL SEND_DATA
   
   MOVLW A' '
   CALL SEND_DATA
   
   BANKSEL pressure_H
   MOVF pressure_H, W
   ANDLW 0xF0
   MOVWF TEMP
   SWAPF TEMP, W
   ADDLW A'0' ; num to ascii
   CALL SEND_DATA      
   
   BANKSEL pressure_H
   MOVF pressure_H, W
   ANDLW 0x0F
   ADDLW A'0' ; num to ascii
   CALL SEND_DATA
   
   BANKSEL pressure_L
   MOVF pressure_L, W
   ANDLW 0xF0
   MOVWF TEMP
   SWAPF TEMP, W
   ADDLW A'0' ; num to ascii
   CALL SEND_DATA      
   
   BANKSEL pressure_L
   MOVF pressure_L, W
   ANDLW 0x0F
   ADDLW A'0' ; num to ascii
   CALL SEND_DATA
   
   MOVLW A'h'
   CALL SEND_DATA
   
   MOVLW A'P'
   CALL SEND_DATA
 
   MOVLW A'a'
   CALL SEND_DATA
   
   MOVLW   0xC0    
   CALL    SEND_CMD
   
   BANKSEL light_intensity_H
   MOVF light_intensity_H, W
   ANDLW 0x0F
   ADDLW A'0' ; num to ascii
   CALL SEND_DATA   
   
   BANKSEL light_intensity_M
   MOVF light_intensity_M, W
   ANDLW 0xF0
   MOVWF TEMP
   SWAPF TEMP, W
   ADDLW A'0' ; num to ascii
   CALL SEND_DATA      
   
   BANKSEL light_intensity_M
   MOVF light_intensity_M, W
   ANDLW 0x0F
   ADDLW A'0' ; num to ascii
   CALL SEND_DATA
   
   BANKSEL light_intensity_L
   MOVF light_intensity_L, W
   ANDLW 0xF0
   MOVWF TEMP
   SWAPF TEMP, W
   ADDLW A'0' ; num to ascii
   CALL SEND_DATA      
   
   BANKSEL light_intensity_L
   MOVF light_intensity_L, W
   ANDLW 0x0F
   ADDLW A'0' ; num to ascii
   CALL SEND_DATA   
  
   MOVLW A'L'
   CALL SEND_DATA
   
   MOVLW A'u'
   CALL SEND_DATA
 
   MOVLW A'x'
   CALL SEND_DATA
   
   MOVLW A' '
   CALL SEND_DATA
   
   BANKSEL curtain_H
   MOVF curtain_H, W
   ANDLW 0x0F
   ADDLW A'0' ; num to ascii
   CALL SEND_DATA
  
   
   BANKSEL curtain_L
   MOVF curtain_L, W
   ANDLW 0xF0
   MOVWF TEMP
   SWAPF TEMP, W
   ADDLW A'0' ; num to ascii
   CALL SEND_DATA      
   
   MOVLW A'.'
   CALL SEND_DATA
   
   BANKSEL curtain_L
   MOVF curtain_L, W
   ANDLW 0x0F
   ADDLW A'0' ; num to ascii
   CALL SEND_DATA   
   
   MOVLW A'%'
   CALL SEND_DATA 
   
   MOVLW A' '
   CALL SEND_DATA
 
   MOVLW A' '
   CALL SEND_DATA
   
   MOVLW d'100'
   CALL DELAY
   
   BANKSEL pressure_L
   INCF pressure_L, F
   
   GOTO DISPLAY_NEXT_FRAME


SEND_CMD:
    BANKSEL LCD_TEMP
    MOVWF   LCD_TEMP
    BCF     RS_VAL, 0       ; RS = 0 for Command
    GOTO    LCD_OUT

    ; only ascii or code version of character
SEND_DATA:
    BANKSEL LCD_TEMP
    MOVWF   LCD_TEMP
    BSF     RS_VAL, 0       ; RS = 1 for Data
    GOTO    LCD_OUT

LCD_OUT:
    
    ; --- High Nibble ---
    MOVF    LCD_TEMP, W
    ANDLW   0xF0            ; Get 0x30
    MOVWF   TEMP            ; Use 'TEMP' as a shadow register
    BTFSC   RS_VAL, 0       ; If it's data...
    BSF     TEMP, LCD_RS    ; Set RS in the shadow register
    MOVF    TEMP, W         ; Move shadowed value to W
    BANKSEL LCD_PORT
    MOVWF   LCD_PORT        ; Now move the final result to the actual port
    CALL    PULSE_EN
    
    ; --- Low Nibble ---
    BANKSEL LCD_TEMP
    SWAPF   LCD_TEMP, W
    ANDLW   0xF0            ; Get 0x20
    MOVWF   TEMP            ; Shadow again
    BTFSC   RS_VAL, 0
    BSF     TEMP, LCD_RS    ; Set RS
    MOVF    TEMP, W
    BANKSEL LCD_PORT
    MOVWF   LCD_PORT
    CALL    PULSE_EN
    
    CALL    DELAY_50US
    RETURN
    
INIT_VALS:
    BANKSEL temprature_H
    MOVLW 0x02
    MOVWF temprature_H
    MOVLW 0x31
    MOVWF temprature_L ;temp 23.1
    
    MOVLW 0x30
    MOVWF pressure_H
    
    MOVLW 0x31
    MOVWF pressure_L ;pressure 3031
    
    MOVLW 0x01
    MOVWF light_intensity_H 
    
    MOVLW 0x23
    MOVWF light_intensity_M
    
    MOVLW 0x45
    MOVWF light_intensity_L ;light 12345
    
    MOVLW 0x05
    MOVWF curtain_H
    
    MOVLW 0X00
    MOVWF curtain_L ; curtain 50.0
    
    RETURN
    
    
    

    
    
PRINT_HIGH:
    MOVF INDF, W
    ANDLW 0XF0
    MOVF CMD_TEMP, F
    SWAPF CMD_TEMP, W
    CALL NUM_TO_ASCII
    CALL SEND_DATA
    RETURN
PRINT_LOW:
    MOVF INDF, W
    ANDLW 0x0F
    CALL NUM_TO_ASCII
    CALL SEND_DATA
    RETURN
    

    
PULSE_EN:
    banksel LCD_PORT
    BSF LCD_PORT, LCD_EN
    NOP
    NOP
    NOP ; safe even in 20Mhz
    BCF LCD_PORT, LCD_EN
    RETURN
   
   
   

    
DELAY:                   ; Millisecond delay (W = ms)
    MOVWF   delay_j2
D1: MOVLW   d'200'
    MOVWF   delay_j1
D2: MOVLW   d'3'
    MOVWF   delay_j0
D3: DECFSZ  delay_j0, f
    GOTO    D3
    DECFSZ  delay_j1, f
    GOTO    D2
    DECFSZ  delay_j2, f
    GOTO    D1
    RETURN

DELAY_50US:                ; ~50us delay
    MOVLW   d'32'
    MOVWF   delay_j0
D4: DECFSZ  delay_j0, f
    GOTO    D4
    RETURN

    
NUM_TO_ASCII:
    ADDLW  A'0'
    RETURN
    
END
    
    
    
    
    
    
    
    

