# cobolc — COBOL → MIPS compiler

[Português](README.md) | **English**

Course project (EP) for **Introduction to Compilers**. `cobolc` is a compiler written in Go that translates fixed-format COBOL into **MIPS assembly** to run on the **MARS** simulator. It follows the course specification (*COBOL Compiler Textual Specification*) and implements every phase: lexical, syntax and semantic analysis, plus final code generation, with no intermediate representation.

> Note: the compiler's messages and the generated reports are in Portuguese.

---

## Contents

- [What it does](#what-it-does)
- [Usage](#usage)
- [Architecture](#architecture)
- [Lexical analysis](#lexical-analysis)
- [Syntax and semantic analysis](#syntax-and-semantic-analysis)
- [MIPS generation](#mips-generation)
- [Design decisions](#design-decisions)
- [Tests](#tests)
- [Limitations](#limitations)
- [Folder layout](#folder-layout)
- [License](#license)

---

## What it does

Given a COBOL file, `cobolc`:

1. **Preprocesses** `COPY name.` and `COPY name REPLACING ==a== BY ==b==.`, expanding the copybook (searched in the source folder and in `-I`).
2. **Produces the token stream**, honoring the column layout, and reports lexical errors.
3. **Parses** the 4 divisions and the statements, reporting every syntax error it finds.
4. **Analyzes semantics**: symbol table and the 4 checks of §4 of the specification.
5. **Links the subprograms** called by `CALL 'NAME'`: looks for `NAME.cbl`/`NAME.cob` in the source folder and in `-I`, compiles each one and puts everything in the same `.asm`.
6. **Generates MIPS `.asm`**, which MARS runs with the same output as GnuCOBOL.

If any phase fails, the program lists the errors (line, column, message), **does not write the `.asm`** and exits with code 1.

---

## Usage

### Requirements

- Go **1.26** or newer.
- To run the result: Java and **MARS** (`Mars4_5.jar`).
- For the tests: `cobc` (GnuCOBOL 3.2) and MARS at `tools/mars/Mars4_5.jar`.

### Build and run

```bash
go build -o cobolc ./cmd/cobolc
./cobolc tests/input_programs/CAIXAREG.cbl            # writes outputs/CAIXAREG.asm
java -jar Mars4_5.jar nc sm outputs/CAIXAREG.asm
```

The `.asm` is written to `outputs/<source name>.asm` (in the folder you run from). `-asm name.asm` without a folder also goes to `outputs/`; with a folder (`-asm /tmp/x.asm`) it stays where you put it.

| Flag | Description |
|---|---|
| `-asm <file.asm>` | MIPS output file (without a folder, written to `outputs/`). |
| `-o <file.txt>` | Writes the full report (token stream, COPY, lexical, syntax and semantic errors). Written even on errors. |
| `-tokens` | Prints the token stream to the terminal (by default only errors and the result are shown). |
| `-I <folder>` | Extra folder to search copybooks and subprograms (repeatable). |
| `-debug` | Includes debugging lines (column 7 = `D`). Without it they are ignored as comments. |

**Exit code:** `0` on success; `1` on an error in any phase or a read/write failure.

### Running on MARS

The code only uses syscalls 4, 8, 10, 11, 13, 14, 15, 16, 17, 30 and 43. For output identical to GnuCOBOL (accented bytes), run:

```bash
java -Dfile.encoding=ISO-8859-1 -Dstdout.encoding=ISO-8859-1 -jar Mars4_5.jar nc me sm out.asm < input.txt
```

`me` sends MARS messages to stderr; without it MARS appends an empty line to the output.

**Data files in another folder:** the file name is fixed in the COBOL (`'CADASTRO2.dat'`). To let the program find (and write) its files in any folder, without `cd`, pass the folder (or the path of the file itself) after the `.asm` with `pa`:

```bash
java -Dfile.encoding=ISO-8859-1 -Dstdout.encoding=ISO-8859-1 -jar Mars4_5.jar nc me sm outputs/BUSCA01A.asm pa tests/data/BUSCA01A < input.txt
```

A relative name in the COBOL is looked up in that folder (which must exist) and whatever the program creates or rewrites stays there; an absolute name is unchanged; without `pa` the current folder is used. `pa` also accepts the path of a **file** (`pa /anywhere/ESTOQUE.dat`): the program reads and writes that file when it has the COBOL's name or when the program uses a single file (then any name works); the program's other files stay in its folder. It matches GnuCOBOL's `COB_FILE_PATH`. The starting data of every program that reads a file is in `tests/data/<PROGRAM>/`; programs that write change what you pass, so copy the folder first.

A shortcut that compiles, prepares the data and runs: `scripts/demo.sh [-i] [-d folder-or-file] PROGRAM` (`-i` reads from the keyboard; without `-d` it works on a throwaway copy in `/tmp/demo/<PROGRAM>`; with `-d` it writes to the folder or file you give).

---

## Architecture

```
source .cob/.cbl ─► preprocess ─► lexer ─► parser ─► semantic ─► codegen/mips ─► .asm
                    (COPY)         tokens    AST      symbols      + runtime
```

| Package | Role |
|---|---|
| `cmd/cobolc` | Entry point: flags, phase orchestration, report. |
| `internal/source` | Source file reading. |
| `internal/preprocess` | `COPY` expansion. |
| `internal/token`, `internal/lexer` | Tokens and lexical analysis (`TokenStream`: ordered tokens + errors). |
| `internal/diagnostic` | Errors with the §6 severities (`I`, `W`, `E`, `S`). |
| `internal/ast` | Syntax tree nodes: data, statements, expressions, conditions. |
| `internal/parser` | Recursive-descent parser with per-sentence error recovery. |
| `internal/semantic` | PIC, symbol table, memory layout and §4 checks. |
| `internal/codegen/mips` | MIPS generator and `runtime/*.s` (routines embedded with `go:embed`). |
| `internal/report` | Text report (terminal and `.txt`). |

---

## Lexical analysis

### Column layout (§2.1)

| Columns | Area | Handling |
|---|---|---|
| 1–6 | Sequence | Ignored. |
| 7 | Indicator | `*` or `/` = comment · `-` = continuation · `D` = debugging · space = normal line. Any other character is an error. |
| 8–72 | Areas A and B | Read as code. |
| 73–80 | Program | Ignored. |

Continuation applies to **literals** and to **words** split at the end of column 72 (`T` + `-AB-TRABALHADOR` = `TAB-TRABALHADOR`).

### Token categories

`KEYWORD`, `IDENT`, `NUMBER`, `STRING`, `PICTURE-STRING`, `OPERATOR`, `PERIOD`, `COMMA`, `SEMICOLON`, `LPAREN`, `RPAREN` and `EOF`. Verbs and clauses the specification does not list (`ADD`, `INSPECT`, `SEARCH`…) come out as `IDENT` and are recognized by the parser.

### Lexical errors

All `E`, formatted as `[E] linha L, col C: message`: invalid character, `_` outside the program name, unterminated literal, continuation without a quote, identifier over 30 characters or with a leading/trailing hyphen, number with two decimal points, invalid column-7 indicator and **git merge conflict marker**. The free text of the `AUTHOR`, `INSTALLATION`, `DATE-WRITTEN`, `DATE-COMPILED`, `SECURITY` and `REMARKS` paragraphs (IDENTIFICATION) does not raise invalid-character errors.

---

## Syntax and semantic analysis

### Syntax

Recognizes `IDENTIFICATION` (including `AUTHOR`, `REMARKS`…), `ENVIRONMENT` (`SPECIAL-NAMES`, `SELECT`), `DATA` (`FD`, levels `01`–`49` and `77`, `PIC`, `VALUE(S)`, `OCCURS`, `INDEXED BY`, `USAGE`) and `PROCEDURE` with sections and paragraphs. Statements: `DISPLAY`, `ACCEPT`, `MOVE`, `ADD`, `SUBTRACT`, `MULTIPLY`, `DIVIDE`, `COMPUTE` (with `GIVING`, `REMAINDER`, `ON SIZE ERROR`), `IF/ELSE` (with or without `END-IF`), `EVALUATE`, `PERFORM` (plain, `UNTIL`, `THRU`, `VARYING` and inline with `END-PERFORM`), `INITIALIZE` (with `REPLACING`), `GO TO`, `SET` (including `TO TRUE`), `SEARCH`/`SEARCH ALL`, `INSPECT`, `UNSTRING`, `CALL`, `OPEN`, `CLOSE`, `READ`, `WRITE`, `START`, `STOP RUN`, `GOBACK`, `EXIT` (`PERFORM`, `PARAGRAPH`, `SECTION`, `PROGRAM`), `CONTINUE`, `MOVE CORRESPONDING`, `ACCEPT ... FROM DATE/TIME/DAY` and the functions `UPPER-CASE`, `REVERSE`, `MOD`, `INTEGER`, `ORD`, `LENGTH`, `INTEGER-OF-DATE` and `RANDOM`; data with `REDEFINES`, level 88 and `COMP`. Expressions with `**`, `* /`, `+ -`; conditions with `AND/OR/NOT`, symbolic or word relations (`EQUAL`, `GREATER`…), abbreviated conditions and `IS NUMERIC`.

### Semantics (§4)

| Check | Example message |
|---|---|
| `MOVE` from `PIC A` to `PIC 9` | `MOVE inválido: item alfabético (PIC A) não pode ser movido para o item numérico 'NUM'` |
| Duplicate identifier, ambiguous reference (resolved with `OF`) | `identificador 'CONT' declarado mais de uma vez no mesmo escopo` · `referência ambígua a 'CAMPO'; qualifique com OF` |
| Missing `PERFORM`/`GO TO` target | `parágrafo ou seção 'FALTA' não declarado na PROCEDURE DIVISION` |
| File operation without `SELECT` and `FD` | `arquivo 'X' não declarado em FILE-CONTROL (SELECT)` · `arquivo 'Y' sem descritor FD na FILE SECTION` |

It also checks undeclared identifiers, missing or extra subscripts, `SEARCH` without `INDEXED BY` and `VALUE` incompatible with the `PIC`.

---

## MIPS generation

- **Data:** one static block whose initial image is computed at compile time (`VALUE`, zeros for numerics, spaces for text). Groups, `OCCURS` and subscripts become `base + (i-1)*size`.
- **Numbers:** kept as ASCII digits, as in COBOL (`DISPLAY` usage), with sign overpunch. Arithmetic works on 40-digit decimal vectors: add, subtract, multiply, long (truncating) division, power with an integer exponent. No floating point, no 32-bit limit.
- **`PERFORM`:** software return stack; every paragraph or section end checks the top of the stack. Works with recursion and sections.
- **`ON SIZE ERROR`:** target untouched on overflow; without the clause, high-order digits are truncated.
- **Edited pictures:** `PIC -ZZZZZZZZZ9.99`, `ZZZ.ZZZ.ZZZ,ZZ` (with `DECIMAL-POINT IS COMMA`), `Z`, `*`, `9`, `+`, `-`, `CR`, `DB`, `B`, `0`, `/`, `$` and separators.
- **Files:** `SEQUENTIAL` (fixed records), `LINE SEQUENTIAL` and `INDEXED` (in-memory table looked up by key, written on `CLOSE`), with `FILE STATUS` 00, 10, 22, 23, 34, 35, 37, 41, 42, 47 and 48.
- **`INSPECT`:** `TALLYING`, `REPLACING` and `CONVERTING`, with `BEFORE`/`AFTER INITIAL`.

---

## Design decisions

| Decision | Reason |
|---|---|
| Implementation in **Go** | Performance. |
| **MIPS (MARS)** backend | Professor's recommendation, for simplicity. Replaces the C target in §5. |
| Hand-written lexer and parser | Many rules depend on columns and context. |
| COBOL words are contextual in the parser | Keeps the lexer stable and avoids reserving names such as `NAME`. |
| `_` only in the program name | §2.2 does not allow `_`, but three examples use it in `PROGRAM-ID`. |
| `OPERATOR` category | §2.2 only lists `. , ; ( )`, but the examples use `=`, `>`, `**`. |
| Word continuation | Without it, `TAB-TRABALHADOR` (`tests/error_programs/prog004_folha_pgto_erros.cob`) would not exist. |
| Case-insensitive | COBOL standard; literals are preserved. |
| `D` lines ignored; `-debug` includes them | COBOL standard. |
| **GnuCOBOL** reference outputs (default `cobc` dialect) | Source of truth for numeric `DISPLAY` (decimal point and leading sign), numeric `ACCEPT` and files. `-std=ibm` is not usable: it leaves storage without `VALUE` as NUL bytes. |
| `CAD0005A` with the merge conflict resolved | The source had `<<<<<<< HEAD`/`=======`/`>>>>>>>` on lines 97–101; the `HEAD` side was kept (both sides were the same `DISPLAY`, differing by one space). The error is still covered by `tests/lexical_programs/lex002_conflito_merge.cob`. |
| Original `COPY002A.cpy` | Replaces the copybook that had been inferred from usage; it comes from the COBOL Dicas repository (`inputs/codigo_fonte_cobol`). |
| `.asm` in `outputs/` | Keeps generated files apart from versioned ones; the folder is the current directory's and git ignores its content. |
| Data files through MARS `pa` | MARS does not read environment variables; the program arguments (`pa`) play the role of `COB_FILE_PATH`, without `cd`. The given file is used for both reading and writing, so the program does not save elsewhere. |

---

## Tests

Validation programs live in `tests/input_programs/`: 8 `.cbl` programs from the COBOL Dicas repository (`inputs/codigo_fonte_cobol`) plus 2 copybooks. Inputs are in `tests/stdin/`, the starting data of the programs that read files in `tests/data/<PROGRAM>/` (34 folders; many also repeated in `tests/smoke/<PROGRAM>.data/`), expected outputs (produced by GnuCOBOL) in `tests/expected/`.

| Script | What it does |
|---|---|
| `scripts/run-mips-tests.sh [program]` | Compiles each program in `tests/programs.txt`, runs it on MARS and compares the output (and generated files) with `tests/expected/`; it also runs `BUSCA01A` and `CAD0005A` from an empty folder with `pa <data folder>`, and `CAD0005A` and `CAD0004A` with `pa <file>` (the program reads and writes the given file). The `.asm` files go to `outputs/`. |
| `scripts/run-tests.sh` | Runs the compiler on each program and writes the report to `tests/outputs/`. |
| `scripts/run-error-tests.sh` | Checks the inserted lexical errors (`tests/error_programs/`), the semantic errors (`tests/semantic_programs/`) and the rejection of the programs in `tests/rejected.txt`. |
| `scripts/gen-reference.sh` | Regenerates `tests/expected/` with `cobc`, including the runtime-error cases in `tests/runtime_errors.txt` (output + error message + exit code). |
| `scripts/scan-fontes.sh [-v]` | Compiles every source in `inputs/codigo_fonte_cobol/` and lists the ones that pass; exits 1 if a program in `tests/fontes_alvo.txt` fails. |
| `scripts/fuzz-fontes.py N PROGRAM...` | Differential fuzz: N random inputs per program, `cobc` × MARS; one output must be a prefix of the other. |
| `scripts/smoke-fontes.sh [-v] [program]` | Runs each target source on `cobc` and on MARS (same input, own work folder) and compares output and exit code. Inputs in `tests/smoke/`. |
| `scripts/demo.sh [-i] [-d folder-or-file] PROGRAM` | Compiles a source from `inputs/codigo_fonte_cobol/`, prepares the data from `tests/data/<PROGRAM>/` and runs it on MARS (`-i` reads from the keyboard; `-d` writes to the folder or file you give, instead of a copy in `/tmp/demo`). |

Current result: **27/27** programs and scenarios with output identical to GnuCOBOL (5 of them abort with the same message and exit code; the others include runs from another folder with `pa`); **7/7** programs with lexical errors detected; **14/14** expected rejections; **2/2** accepted programs (free text and `COPY REPLACING`); **74 of 83** COBOL Dicas sources compile (the other 9: SQL/CICS, screen I/O, empty file and defects `cobc` also rejects); the smoke test runs 63 of them on both sides with no hangs, and the 4 remaining differences are ncurses and a time written to a file.

---

## Limitations

- `**` only with an integer exponent.
- `CALL` only with a literal name and no `RETURNING`; the subprogram must be a `.cbl`/`.cob` file in the source folder or in `-I`. Without the source the program compiles and aborts at run time (`libcob: error: module 'X' not found`), like GnuCOBOL.
- `CALL` arguments are copied in and back out (no shared memory); no recursion.
- `SCREEN SECTION`, `EXEC SQL/CICS`, `CRT STATUS` and `AT`/`LINE`/`COLUMN` are not supported and give a clear error.
- `COMP`, `COMP-3` and `BINARY` are treated as decimal `DISPLAY` (only the in-memory size changes).
- `ACCEPT ... FROM DATE/TIME` uses the time zone of the machine that compiled (fixed offset, no daylight saving).
- `SEARCH ALL` walks the table sequentially (same result for unique keys); `FUNCTION RANDOM` does not reproduce GnuCOBOL's sequence.
- `LINE SEQUENTIAL`: on a line longer than the record the excess is dropped (`cobc` returns it as extra records).
- `DISPLAY` numeric field holding non-digit data (read from a file, for example): `MOVE` and comparison between fields with the same `PIC` convert to a number, while `cobc` copies and compares the bytes.
- The indexed file is simulated (up to 256 records) in its own format, not ISAM-compatible.
- `COPY ... REPLACING` accepts `==pseudo-text==` and words; `LEADING`/`TRAILING`, literal operands and quoted copybook names are not supported.
- MARS leaves a descriptor stuck (and blocks the name) when an `OPEN` fails; the runtime closes the stuck descriptor right after the failure.
- A file error without `FILE STATUS` ends the program like GnuCOBOL (`libcob: error: ... (status = NN) for file X`, exit 1); MARS has a single output stream, so the message goes to standard output.

---

## Folder layout

```
.
├── cmd/cobolc/              # executable
├── internal/
│   ├── ast/  codegen/mips/  diagnostic/  lexer/  parser/
│   ├── preprocess/  report/  semantic/  source/  token/
│   └── codegen/mips/runtime/   # MIPS routines (core, str, num, edit, inspect, file, clock)
├── scripts/                 # run-mips-tests, run-tests, run-error-tests, gen-reference, scan/smoke/fuzz, demo
├── inputs/codigo_fonte_cobol/   # the professor's COBOL sources
├── outputs/                 # generated .asm (ignored by git)
├── examples/hello.cbl
└── tests/
    ├── input_programs/  stdin/  data/  smoke/  expected/  outputs/
    └── error_programs/  error_outputs/  semantic_programs/  rejected.txt  programs.txt
```

---

## License

Distributed under the MIT license. See [LICENSE](LICENSE). The programs in `tests/input_programs/` come from [ebasso/cobol-exemplos](https://github.com/ebasso/cobol-exemplos) and keep their original license (`tests/LICENSE`).
