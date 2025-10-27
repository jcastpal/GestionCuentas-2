       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCOUNT-MANAGER.
       AUTHOR. Gemini.

       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CHOICE             PIC X.
       01 WS-PROGRAM-STATUS     PIC S9(9) VALUE 0.

      * Record structure for account data
       COPY 'ACCOUNT-REC.CPY'.

      * Variables for C function calls
       01 WS-TRANSACTION-AMOUNT-DISP PIC Z(12)9.99.
       01 WS-TRANSACTION-AMOUNT      PIC S9(13)V99 COMP-3.

      * Variables for C function calls
       01 DB-CONNECT-STATUS     PIC S9(9) COMP-5.
       01 FETCH-STATUS          PIC S9(9) COMP-5.
       01 CREATE-STATUS         PIC S9(9) COMP-5.
       01 UPDATE-STATUS         PIC S9(9) COMP-5.

       01 ACC-NUMBER-C          PIC X(11). *> C strings are null-terminated
       01 CUSTOMER-NAME-C       PIC X(101).
       01 BALANCE-C             USAGE IS COMP-2. *> Double precision float

       PROCEDURE DIVISION.
       MAIN-LOGIC.
           DISPLAY "Connecting to database...".
           CALL "db_connect" RETURNING DB-CONNECT-STATUS.
           IF DB-CONNECT-STATUS NOT = 0 THEN
              DISPLAY "ERROR: Could not connect to database."
              MOVE -1 TO WS-PROGRAM-STATUS
              GO TO END-PROGRAM
           END-IF.

           PERFORM UNTIL WS-CHOICE = '5'
               DISPLAY "====================================="
               DISPLAY "      BANK ACCOUNT MANAGEMENT"
               DISPLAY "====================================="
               DISPLAY "1. Create New Account"
               DISPLAY "2. Make a Deposit"
               DISPLAY "3. Make a Withdrawal"
               DISPLAY "4. Query Balance"
               DISPLAY "5. Exit"
               DISPLAY "-------------------------------------"
               DISPLAY "Enter your choice: " WITH NO ADVANCING
               ACCEPT WS-CHOICE

               EVALUATE WS-CHOICE
                   WHEN '1'
                       PERFORM CREATE-NEW-ACCOUNT
                   WHEN '2'
                       PERFORM MAKE-DEPOSIT
                   WHEN '3'
                       PERFORM MAKE-WITHDRAWAL
                   WHEN '4'
                       PERFORM QUERY-BALANCE
                   WHEN '5'
                       DISPLAY "Exiting program."
                   WHEN OTHER
                       DISPLAY "Invalid choice, please try again."
               END-EVALUATE
           END-PERFORM.

       END-PROGRAM.
           DISPLAY "Disconnecting from database...".
           CALL "db_disconnect".
           STOP RUN RETURNING WS-PROGRAM-STATUS.

       CREATE-NEW-ACCOUNT.
           DISPLAY " ".
           DISPLAY "*** Create New Account ***".
           DISPLAY "Enter New Account Number (10 chars): " WITH NO ADVANCING.
           ACCEPT ACC-NUMBER.
           DISPLAY "Enter Customer Name (100 chars): " WITH NO ADVANCING.
           ACCEPT ACC-CUSTOMER-NAME.
           DISPLAY "Enter Initial Balance: " WITH NO ADVANCING.
           ACCEPT ACC-BALANCE-DISP.

      *    Prepare C-style null-terminated strings
           MOVE ACC-NUMBER TO ACC-NUMBER-C.
           INSPECT ACC-NUMBER-C REPLACING FIRST UNUSED TRAILING BY LOW-VALUE.
           MOVE ACC-CUSTOMER-NAME TO CUSTOMER-NAME-C.
           INSPECT CUSTOMER-NAME-C REPLACING FIRST UNUSED TRAILING BY LOW-VALUE.

      *    Convert display balance to computational
           MOVE ACC-BALANCE-DISP TO ACC-BALANCE.
           MOVE ACC-BALANCE TO BALANCE-C.

           CALL "create_account" USING BY REFERENCE ACC-NUMBER-C,
                                       BY REFERENCE CUSTOMER-NAME-C,
                                       BY VALUE BALANCE-C
                                 RETURNING CREATE-STATUS.

           IF CREATE-STATUS = 0 THEN
               DISPLAY "SUCCESS: Account created successfully."
           ELSE
               DISPLAY "ERROR: Could not create account. It may already exist."
           END-IF.
           DISPLAY " ".

       MAKE-DEPOSIT.
           DISPLAY " ".
           DISPLAY "*** Make a Deposit ***".
           PERFORM GET-ACCOUNT-AND-AMOUNT.

           CALL "fetch_account" USING BY REFERENCE ACC-NUMBER-C,
                                     BY REFERENCE CUSTOMER-NAME-C,
                                     BY REFERENCE BALANCE-C
                               RETURNING FETCH-STATUS.

           IF FETCH-STATUS = 0 THEN
               MOVE BALANCE-C TO ACC-BALANCE
               ADD WS-TRANSACTION-AMOUNT TO ACC-BALANCE
               MOVE ACC-BALANCE TO BALANCE-C
               PERFORM UPDATE-ACCOUNT-BALANCE
           ELSE
               DISPLAY "ERROR: Account not found."
           END-IF.
           DISPLAY " ".

       MAKE-WITHDRAWAL.
           DISPLAY " ".
           DISPLAY "*** Make a Withdrawal ***".
           PERFORM GET-ACCOUNT-AND-AMOUNT.

           CALL "fetch_account" USING BY REFERENCE ACC-NUMBER-C,
                                     BY REFERENCE CUSTOMER-NAME-C,
                                     BY REFERENCE BALANCE-C
                               RETURNING FETCH-STATUS.

           IF FETCH-STATUS = 0 THEN
               MOVE BALANCE-C TO ACC-BALANCE
               IF ACC-BALANCE >= WS-TRANSACTION-AMOUNT THEN
                   SUBTRACT WS-TRANSACTION-AMOUNT FROM ACC-BALANCE
                   MOVE ACC-BALANCE TO BALANCE-C
                   PERFORM UPDATE-ACCOUNT-BALANCE
               ELSE
                   DISPLAY "ERROR: Insufficient funds."
               END-IF
           ELSE
               DISPLAY "ERROR: Account not found."
           END-IF.
           DISPLAY " ".

       UPDATE-ACCOUNT-BALANCE.
           CALL "update_balance" USING BY REFERENCE ACC-NUMBER-C,
                                       BY VALUE BALANCE-C
                                 RETURNING UPDATE-STATUS.
           IF UPDATE-STATUS = 0 THEN
               DISPLAY "SUCCESS: Transaction completed."
           ELSE
               DISPLAY "ERROR: Failed to update balance."
           END-IF.

       GET-ACCOUNT-AND-AMOUNT.
           DISPLAY "Enter Account Number (10 chars): " WITH NO ADVANCING.
           ACCEPT ACC-NUMBER.
           MOVE ACC-NUMBER TO ACC-NUMBER-C.
           INSPECT ACC-NUMBER-C REPLACING FIRST UNUSED TRAILING BY LOW-VALUE.

           DISPLAY "Enter Amount: " WITH NO ADVANCING.
           ACCEPT WS-TRANSACTION-AMOUNT-DISP.
           MOVE WS-TRANSACTION-AMOUNT-DISP TO WS-TRANSACTION-AMOUNT.

       QUERY-BALANCE.
           DISPLAY " ".
           DISPLAY "*** Query Account Balance ***".
           DISPLAY "Enter Account Number (10 chars): " WITH NO ADVANCING.
           ACCEPT ACC-NUMBER.

      *    Prepare C-style null-terminated string
           MOVE ACC-NUMBER TO ACC-NUMBER-C.
           INSPECT ACC-NUMBER-C REPLACING FIRST UNUSED TRAILING
               BY LOW-VALUE.

           CALL "fetch_account" USING BY REFERENCE ACC-NUMBER-C,
                                     BY REFERENCE CUSTOMER-NAME-C,
                                     BY REFERENCE BALANCE-C
                               RETURNING FETCH-STATUS.

           EVALUATE FETCH-STATUS
               WHEN 0 *> Found
                   MOVE BALANCE-C TO ACC-BALANCE
                   MOVE ACC-BALANCE TO ACC-BALANCE-DISP
                   DISPLAY "-------------------------------------"
                   DISPLAY "Account Number: " ACC-NUMBER
                   DISPLAY "Customer Name:  " CUSTOMER-NAME-C
                   DISPLAY "Balance:         $" ACC-BALANCE-DISP
                   DISPLAY "-------------------------------------"
               WHEN 1 *> Not Found
                   DISPLAY "ERROR: Account not found."
               WHEN OTHER *> Error
                   DISPLAY "ERROR: Database query failed."
           END-EVALUATE.
           DISPLAY " ".
