# tests

| Pasta / arquivo | Conteúdo |
|---|---|
| `input_programs/` | Programas `.cbl` e copybooks validados no MARS (lista em `programs.txt`) |
| `stdin/` | Entradas digitadas (`<programa>.in`, `.in2` para a segunda execução) |
| `data/<programa>/`, `smoke/<programa>.data/` | Arquivos de dados de partida (`.dat`) de cada programa |
| `smoke/<programa>.in` | Entrada digitada usada pelo `smoke-fontes.sh` e pelo `demo.sh` |
| `expected/` | Saídas geradas pelo GnuCOBOL (`.out`) e arquivos gravados pelo programa (`.files`) |
| `outputs/`, `error_outputs/` | Relatórios do compilador |
| `error_programs/` | Programas com erros léxicos inseridos |
| `semantic_programs/`, `copy_programs/`, `lexical_programs/`, `feature_programs/` | Casos de erro semântico, `COPY`, léxico e recursos novos |
| `rejected.txt`, `accepted.txt` | Programas que devem ser rejeitados / aceitos |
| `fontes_alvo.txt`, `fontes_fora_de_escopo.txt` | Programas que o `scan-fontes.sh` exige compilar / os que ficam de fora, com o motivo |

Os fontes do repositório COBOL Dicas ficam em `inputs/codigo_fonte_cobol/` e os `.asm` gerados em `outputs/` (na raiz do projeto).

Referência: `cobc -x -I tests/input_programs -o bin/prog prog.cbl` (dialeto padrão, sem `-std=ibm`).
