
Fraud detection og AML-håndtering:

- Input filer KundeOplysninger.txt og SanctionList.txt.
- Match kunder med sanktionspersoner på navn, aliaser, fødselsdato og land.
- Beregn match-procent med Levenshtein Distance og generer en rapport


TODO:
- README
- Review kode
- https://www.geeksforgeeks.org/dsa/introduction-to-levenshtein-distance/


### Levenshtein distance using Iterative with the full matrix approach
The iterative technique with a full matrix uses a 2D matrix to hold the intermediate results of the Levenshtein distance calculation. It begins with empty strings and iteratively fills the matrix row by row. It computes the minimum cost of insertions, deletions, and replacements based on the characters of both strings. 


## Getting Started

- Download GnuCOBOL:
    - https://superbol.eu/developers/windows/
- Installer GnuCOBOL i mappen:
    - C:\GnuCobol
- Tilføj miljøvariablerne ("Path") for din konto:
    - C:\GnuCobol\bin
- Test installationen:
    - Version: cobc -v
    - Kontroller at mapperne findes: 
        - C:\GnuCOBOL\include
        - C:\GnuCOBOL\lib
- Installer COBOL extention i VS Code: fx 
    - IBM Z Open Editor
    - Bitlang.cobol
- Opret batch fil til at bygge COBOL-program:
    - Opret fil i projekt root: 
        - cobbuild.bat
    - Kopier følgende indhold til cobbuild.bat

```
@echo off 
REM Wrapper til GnuCOBOL på Windows 
REM Sætter include- og lib-stier automatisk 

set COBINC=C:\GnuCobol\include 
set COBLIB=C:\GnuCobol\lib 

REM Tilføj bin-mappen til PATH midlertidigt 
set PATH=C:\GnuCobol\bin;%PATH% 

REM Kald cobc med de rigtige flags
cobc -I"%COBINC%" -L"%COBLIB%" %*
pause

```


## Execute program


- Åben en terminal,fx i VS Code
- Naviger til project folder fx:
    - C:\Users\ .. \aml_cobol
- Build .exe fil fx i PowerShell: 
```
./cobbuild.bat -x aml.cob -o aml.exe -lcob

```

- kør filen: 
```
./aml.exe
./statistik.exe
```

## Output 

- Fil: **SanktionsRapport.txt**

### Eksempel kontoudskrift: 

```
Customer-ID     Customer Name         Sanction ID               Match Name       Match Alias    Match Birthdate  Match Country    Match Total Pct  Alias No.        Lev. dist. Name  Sanction Name         Sanc. alias           Lev. dist. Alias
110774-6042     Emily Harris          S022                      100.0             16.6            0.0            100.0             52.2            3                00               Emily Harris          Mickey                10
160951-2552     Emily Harris          S194                      100.0             25.0            0.0            100.0             55.0            1                00               Emily Harris          Mikael                09
231184-4520     Jacob Hall            S004                      100.0             20.0            0.0            100.0             53.3            1                00               Jacob Hall            John S.               08
231184-4520     Jacob Hall            S072                      100.0             16.6            0.0            100.0             52.2            1                00               Jacob Hall            Johnny Smith          10
070796-5282     Sophia Davis          S085                      100.0             16.6            0.0            100.0             52.2            1                00               Sophia Davis          Johnny Smith          10
070796-5282     Sophia Davis          S062                      100.0             16.6            0.0            100.0             52.2            1                00               Sophia Davis          Jonathan Doe          10
221272-6492     Amelia Thomas         S033                      100.0             30.7            0.0            100.0             56.9            1                00               Amelia Thomas         Alicia Smith          09

```
