       IDENTIFICATION DIVISION.
       PROGRAM-ID. AML.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
       SELECT INPUT-FILE-CUSTOMERS
           ASSIGN TO "Kundeoplysninger.txt"
           ORGANIZATION IS LINE SEQUENTIAL.
           
       SELECT INPUT-FILE-SANCTION
           ASSIGN TO "SanctionList.txt"
           ORGANIZATION IS LINE SEQUENTIAL.

       SELECT OUTPUT-FILE
           ASSIGN TO "SanktionsRapport.txt"
           ORGANIZATION IS LINE SEQUENTIAL.

       DATA DIVISION.
       FILE SECTION.
       FD INPUT-FILE-CUSTOMERS.
       01 INPUT-REC-CUSTOMERS.
           COPY "aml_customer.cpy".

       FD INPUT-FILE-SANCTION.
       01 INPUT-REC-SANCTION.
           COPY "aml_sanction.cpy".

       FD OUTPUT-FILE.
       01 OUTPUT-REC PIC X(300).

       WORKING-STORAGE SECTION.
       01 WS-EOF-CUSTOMERS PIC X(1)   VALUE "N".
       01 WS-EOF-SANCTION PIC X(1)    VALUE "N".

       01 WS-W-NAME                   PIC 999 VALUE 50.
       01 WS-W-ALIAS                  PIC 999 VALUE 50.
       01 WS-W-BIRTH                  PIC 999 VALUE 30.
       01 WS-W-COUNTRY                PIC 999 VALUE 20.
       01 WS-W-SUM                    PIC 999 VALUE 150.
       01 WS-THRESHOLD                PIC 999V9 VALUE 50.0.


       01 WS-SANCTION-TABLE.
        05 WS-SANCTION-ENTRY          OCCURS 200 TIMES.
         10 WS-SANCTION-DATA.
           COPY "aml_sanction.cpy".

       01 WS-CURRENT-SANCTION.
           COPY "aml_sanction.cpy".

       01 WS-SANCTION-COUNT           PIC 9(3) VALUE ZERO.
       01 WS-IX-SANCTION              PIC 9(3) VALUE ZERO.
       01 SANCTION-ALIAS-IX           PIC 99 VALUE ZERO.
       01 WS-STR1                     PIC X(20) VALUE SPACES.
       01 WS-STR2                     PIC X(20) VALUE SPACES.
       01 WS-M                        PIC 99 VALUE 0.
       01 WS-N                        PIC 99 VALUE 0.
       01 WS-I                        PIC 99 VALUE 0.
       01 WS-J                        PIC 99 VALUE 0.
       01 WS-MIN                      PIC 99 VALUE 0.
       01 WS-DISTANCE                 PIC 99 VALUE 0.
       
       01 WS-DP-TABLE.
        05 WS-DP-ROW                  OCCURS 51 TIMES.
         10 WS-DP                     PIC 99 OCCURS 51 TIMES.
       
       01 WS-PCT                      PIC 9(3)V99 VALUE ZERO.
       01 MATCH-PCT-NAME              PIC 999V99 VALUE ZERO.
       
       01 MATCH-PCT-ALIAS-TABLE.
        05 MATCH-PCT-ALIAS            PIC 9(3)V99 OCCURS 5 TIMES.
       
       01 WS-NAME-DISTANCE            PIC 99 VALUE ZERO.
       01 WS-BEST-ALIAS-DISTANCE      PIC 99 VALUE ZERO.
       01 WS-BEST-ALIAS-PCT           PIC 9(3)V99 VALUE ZERO.
       01 WS-BEST-ALIAS-IX            PIC 9 VALUE ZERO.
       01 MATCH-PCT-BIRTHDATE         PIC 999V99 VALUE ZERO.
       01 MATCH-PCT-COUNTRY           PIC 999V99 VALUE ZERO.
       01 MATCH-PCT-TOTAL             PIC 999V99 VALUE ZERO.
       01 WS-CUSTOMER-BIRTHDATE       PIC X(10) VALUE SPACES.
       01 WS-SANCTION-BIRTHDATE       PIC X(10) VALUE SPACES.
       01 WS-WRITE-LINE               PIC X(300) VALUE SPACES.
       01 WS-ED-PCT                   PIC ZZ9.9.
       01 WS-MAX-LENGTH               PIC 99 VALUE 0.
           
       PROCEDURE DIVISION.
           OPEN INPUT INPUT-FILE-CUSTOMERS
           OPEN INPUT INPUT-FILE-SANCTION
           OPEN OUTPUT OUTPUT-FILE
           
           PERFORM LOAD-SANCTION-TABLE
           CLOSE INPUT-FILE-SANCTION
           
           PERFORM WRITE-HEADER
           
           PERFORM UNTIL WS-EOF-CUSTOMERS = "Y"
      
      *    Read each line 
               READ INPUT-FILE-CUSTOMERS
               AT END
                   MOVE "Y" TO WS-EOF-CUSTOMERS
               NOT AT END

                   PERFORM CHECK-SANCTION-LIST

               END-READ
           END-PERFORM
           CLOSE INPUT-FILE-CUSTOMERS
           CLOSE OUTPUT-FILE
           STOP RUN.


       LOAD-SANCTION-TABLE.
      *    Create table/array
           PERFORM UNTIL WS-EOF-SANCTION = "Y"
               READ INPUT-FILE-SANCTION
               AT END
                   MOVE "Y" TO WS-EOF-SANCTION
               NOT AT END
                       IF WS-SANCTION-COUNT >= 200
                           DISPLAY "WS-SANCTION-COUNT >= 200"
                       ELSE
                           ADD 1 TO WS-SANCTION-COUNT
                           MOVE INPUT-REC-SANCTION
                               TO WS-SANCTION-ENTRY(WS-SANCTION-COUNT)
                       END-IF

               END-READ
           END-PERFORM
           EXIT.


       CHECK-SANCTION-LIST.
           PERFORM VARYING WS-IX-SANCTION FROM 1 BY 1 
               UNTIL WS-IX-SANCTION > WS-SANCTION-COUNT

               MOVE WS-SANCTION-ENTRY(WS-IX-SANCTION)
                   TO WS-CURRENT-SANCTION

               PERFORM CHECK-NAME
               PERFORM CHECK-ALIAS
               PERFORM CHECK-BIRTHDAY
               PERFORM CHECK-COUNTRY
               PERFORM CALC-TOTAL

               IF MATCH-PCT-TOTAL >= WS-THRESHOLD
                   PERFORM WRITE-MATCH-LINE
               END-IF
               
           END-PERFORM
           EXIT.


       CHECK-NAME.
           MOVE FUNCTION UPPER-CASE(FUNCTION TRIM(
               CUSTOMER-FULL-NAME OF INPUT-REC-CUSTOMERS))
                   TO WS-STR1
           MOVE FUNCTION UPPER-CASE(FUNCTION TRIM(
               SANCTION-FULL-NAME OF WS-CURRENT-SANCTION))
                   TO WS-STR2
               
           PERFORM CALC-MATCH-PCT

           MOVE WS-PCT TO MATCH-PCT-NAME
           MOVE WS-DISTANCE TO WS-NAME-DISTANCE
           
           EXIT.


       CHECK-ALIAS.
           MOVE 0 TO WS-BEST-ALIAS-PCT
           MOVE 0 TO WS-BEST-ALIAS-IX
           MOVE 0 TO WS-BEST-ALIAS-DISTANCE
           PERFORM VARYING SANCTION-ALIAS-IX FROM 1 BY 1
                 UNTIL SANCTION-ALIAS-IX > 5
               
              IF SANCTION-ALIAS OF WS-CURRENT-SANCTION
                     (SANCTION-ALIAS-IX) = SPACES
                 OR SANCTION-ALIAS OF WS-CURRENT-SANCTION
                     (SANCTION-ALIAS-IX) = "-"
                 MOVE 0 TO MATCH-PCT-ALIAS(SANCTION-ALIAS-IX)

              ELSE
                 MOVE FUNCTION UPPER-CASE(FUNCTION TRIM(
                     CUSTOMER-FULL-NAME OF INPUT-REC-CUSTOMERS))
                     TO WS-STR1
      
                 MOVE FUNCTION UPPER-CASE(FUNCTION TRIM(
                     SANCTION-ALIAS OF WS-CURRENT-SANCTION
                         (SANCTION-ALIAS-IX)))
                     TO WS-STR2
                 
                 PERFORM CALC-MATCH-PCT
                 
                 MOVE WS-PCT TO MATCH-PCT-ALIAS(SANCTION-ALIAS-IX)
      
                 IF WS-PCT > WS-BEST-ALIAS-PCT
                     MOVE WS-PCT TO WS-BEST-ALIAS-PCT
                     MOVE SANCTION-ALIAS-IX TO WS-BEST-ALIAS-IX
                     MOVE WS-DISTANCE TO WS-BEST-ALIAS-DISTANCE
                 END-IF

               END-IF
           END-PERFORM
           EXIT.


       CHECK-BIRTHDAY.
           MOVE 0 TO MATCH-PCT-BIRTHDATE
           MOVE CUSTOMER-BIRTHDATE OF INPUT-REC-CUSTOMERS
               TO WS-CUSTOMER-BIRTHDATE
           MOVE SANCTION-BIRTHDATE OF WS-CURRENT-SANCTION
               TO WS-SANCTION-BIRTHDATE

           IF WS-CUSTOMER-BIRTHDATE(1:6) NOT = SPACES
               AND WS-SANCTION-BIRTHDATE NOT = SPACES
               AND WS-CUSTOMER-BIRTHDATE(1:2) = 
                   WS-SANCTION-BIRTHDATE(9:2)
               AND WS-CUSTOMER-BIRTHDATE(3:2) = 
                   WS-SANCTION-BIRTHDATE(6:2)
               AND WS-CUSTOMER-BIRTHDATE(5:2) = 
                   WS-SANCTION-BIRTHDATE(3:2)
               MOVE 100 TO MATCH-PCT-BIRTHDATE
           END-IF
           EXIT.


       CHECK-COUNTRY.
           MOVE 0 TO MATCH-PCT-COUNTRY
           IF CUSTOMER-COUNTRY-CODE OF INPUT-REC-CUSTOMERS
                 NOT = SPACES
              AND CUSTOMER-COUNTRY-CODE OF INPUT-REC-CUSTOMERS
                 = SANCTION-COUNTRY-CODE OF WS-CURRENT-SANCTION
              MOVE 100 TO MATCH-PCT-COUNTRY
           END-IF
           EXIT.


       CALC-TOTAL.
           COMPUTE MATCH-PCT-TOTAL ROUNDED =
              (WS-W-NAME * MATCH-PCT-NAME
              + WS-W-ALIAS * WS-BEST-ALIAS-PCT
              + WS-W-BIRTH * MATCH-PCT-BIRTHDATE
              + WS-W-COUNTRY * MATCH-PCT-COUNTRY) / WS-W-SUM

           EXIT.


       CALC-MATCH-PCT.
           PERFORM LEVENSHTEIN

           IF WS-M > WS-N
              MOVE WS-M TO WS-MAX-LENGTH
           ELSE
              MOVE WS-N TO WS-MAX-LENGTH
           END-IF
           
           IF WS-MAX-LENGTH = 0
              MOVE 0 TO WS-PCT
           ELSE
              COMPUTE WS-PCT ROUNDED =
                 (WS-MAX-LENGTH - WS-DISTANCE) * 100
                    / WS-MAX-LENGTH
           END-IF
           EXIT.


       LEVENSHTEIN.
      *    https://www.geeksforgeeks.org/dsa/
      *    introduction-to-levenshtein-distance/
           MOVE 0 TO WS-M
           IF WS-STR1 NOT = SPACES
              COMPUTE WS-M = FUNCTION LENGTH(
                 FUNCTION TRIM(WS-STR1 TRAILING))
           END-IF

           MOVE 0 TO WS-N  
           IF WS-STR2 NOT = SPACES
              COMPUTE WS-N = FUNCTION LENGTH(
                 FUNCTION TRIM(WS-STR2 TRAILING))
           END-IF
           
           PERFORM VARYING WS-I FROM 0 BY 1 UNTIL WS-I > WS-M
              MOVE WS-I TO WS-DP(WS-I + 1, 1)
           END-PERFORM

           PERFORM VARYING WS-J FROM 0 BY 1 UNTIL WS-J > WS-N
              MOVE WS-J TO WS-DP(1, WS-J + 1)
           END-PERFORM

           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-M
              PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > WS-N
                 IF WS-STR1(WS-I:1) = WS-STR2(WS-J:1)
                    MOVE WS-DP(WS-I, WS-J)
                       TO WS-DP(WS-I + 1, WS-J + 1)
                 ELSE
                    MOVE WS-DP(WS-I + 1, WS-J) TO WS-MIN
                    IF WS-DP(WS-I, WS-J + 1) < WS-MIN
                       MOVE WS-DP(WS-I, WS-J + 1) TO WS-MIN
                    END-IF
                    IF WS-DP(WS-I, WS-J) < WS-MIN
                       MOVE WS-DP(WS-I, WS-J) TO WS-MIN
                    END-IF
                    COMPUTE WS-DP(WS-I + 1, WS-J + 1) = 1 + WS-MIN
                   END-IF
               END-PERFORM
           END-PERFORM

           MOVE WS-DP(WS-M + 1, WS-N + 1) TO WS-DISTANCE
           EXIT.
           

       WRITE-HEADER.
           MOVE SPACES TO WS-WRITE-LINE
           MOVE "Customer-ID"      TO WS-WRITE-LINE(1:15)
           MOVE "Customer Name"    TO WS-WRITE-LINE(17:20)
           MOVE "Sanction ID"      TO WS-WRITE-LINE(39:15)
           MOVE "Match Name"       TO WS-WRITE-LINE(65:15)
           MOVE "Match Alias"      TO WS-WRITE-LINE(82:15)
           MOVE "Match Birthdate"  TO WS-WRITE-LINE(97:15)
           MOVE "Match Country"    TO WS-WRITE-LINE(114:15)
           MOVE "Match Total Pct"  TO WS-WRITE-LINE(131:15)
           MOVE "Alias No."        TO WS-WRITE-LINE(148:15)
           MOVE "Lev. dist. Name"  TO WS-WRITE-LINE(165:15)
           MOVE "Sanction Name" 
              TO WS-WRITE-LINE(182:20)
           MOVE "Sanc. alias" 
              TO WS-WRITE-LINE(204:20)
           MOVE "Lev. dist. Alias" TO WS-WRITE-LINE(226:15)
           MOVE SPACES TO OUTPUT-REC
           MOVE WS-WRITE-LINE TO OUTPUT-REC
           WRITE OUTPUT-REC
           EXIT.


       WRITE-MATCH-LINE.
           MOVE SPACES TO WS-WRITE-LINE
           MOVE CUSTOMER-ID OF INPUT-REC-CUSTOMERS
              TO WS-WRITE-LINE(1:15)
           MOVE CUSTOMER-FULL-NAME OF INPUT-REC-CUSTOMERS
              TO WS-WRITE-LINE(17:20)
           MOVE SANCTION-ID OF WS-CURRENT-SANCTION
              TO WS-WRITE-LINE(39:15)

           MOVE MATCH-PCT-NAME TO WS-ED-PCT
           MOVE WS-ED-PCT TO WS-WRITE-LINE(65:15)

           MOVE WS-BEST-ALIAS-PCT TO WS-ED-PCT
           MOVE WS-ED-PCT TO WS-WRITE-LINE(82:15)

           MOVE MATCH-PCT-BIRTHDATE TO WS-ED-PCT
           MOVE WS-ED-PCT TO WS-WRITE-LINE(97:15)

           MOVE MATCH-PCT-COUNTRY TO WS-ED-PCT
           MOVE WS-ED-PCT TO WS-WRITE-LINE(114:15)

           MOVE MATCH-PCT-TOTAL TO WS-ED-PCT
           MOVE WS-ED-PCT TO WS-WRITE-LINE(131:15)

           MOVE WS-BEST-ALIAS-IX TO WS-WRITE-LINE(148:15)
           MOVE WS-NAME-DISTANCE TO WS-WRITE-LINE(165:15)
           MOVE SANCTION-FULL-NAME OF WS-CURRENT-SANCTION 
              TO WS-WRITE-LINE(182:20)
           IF WS-BEST-ALIAS-IX > 0
              MOVE SANCTION-ALIAS OF WS-CURRENT-SANCTION
                 (WS-BEST-ALIAS-IX) TO WS-WRITE-LINE(204:20)
              MOVE WS-BEST-ALIAS-DISTANCE
                 TO WS-WRITE-LINE(226:15)
           END-IF

           MOVE SPACES TO OUTPUT-REC
           MOVE WS-WRITE-LINE TO OUTPUT-REC
           WRITE OUTPUT-REC
           EXIT.
