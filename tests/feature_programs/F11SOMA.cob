       IDENTIFICATION DIVISION.
       PROGRAM-ID. F11SOMA.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-A                     PIC 9(03).
       01  LK-B                     PIC 9(03).
       01  LK-RES                   PIC 9(04).
       PROCEDURE DIVISION USING LK-A LK-B LK-RES.
       0000-PRINCIPAL.
           ADD LK-A LK-B GIVING LK-RES
           ADD 1 TO LK-A
           PERFORM 0100-SAIR
           DISPLAY 'NAO DEVE APARECER'
           GOBACK.
       0100-SAIR.
           GOBACK.
