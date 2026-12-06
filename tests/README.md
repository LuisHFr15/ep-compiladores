# tests

| Pasta / arquivo | Conteúdo |
|---|---|
| `input_programs/` | Programas `.cbl` e copybooks validados no MARS (lista em `programs.txt`) |
| `stdin/` | Entradas digitadas (`<programa>.in`, `.in2` para a segunda execução) |
| `expected/` | Saídas geradas pelo GnuCOBOL (`.out`) e arquivos gravados pelo programa (`.files`) |
| `asm/` | `.asm` gerados pelo `cobolc` |
| `outputs/`, `error_outputs/` | Relatórios do compilador |
| `error_programs/` | Programas com erros léxicos inseridos |
| `semantic_programs/`, `copy_programs/`, `lexical_programs/`, `feature_programs/` | Casos de erro semântico, `COPY`, léxico e recursos novos |
| `rejected.txt`, `accepted.txt` | Programas que devem ser rejeitados / aceitos |
| `codigo_fonte_cobol/` | Fontes do repositório COBOL Dicas (ignorado pelo git; lista de alvos em `fontes_alvo.txt`) |
| `fontes_alvo.txt`, `fontes_fora_de_escopo.txt` | Programas que o `scan-fontes.sh` exige compilar / os que ficam de fora, com o motivo |

Referência: `cobc -x -I tests/input_programs -o bin/prog prog.cbl` (dialeto padrão, sem `-std=ibm`).
