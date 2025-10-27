      * ACCOUNT-REC.CPY
      * Copybook for the Account record structure
       01 ACCOUNT-RECORD.
          05 ACC-NUMBER         PIC X(10).
          05 ACC-CUSTOMER-NAME  PIC X(100).
          05 ACC-BALANCE        PIC S9(13)V99 COMP-3.
          05 ACC-BALANCE-DISP   PIC Z(12)9.99.
