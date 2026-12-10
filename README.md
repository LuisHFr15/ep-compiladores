# cobolc — compilador COBOL → MIPS

**Português** | [English](README.en.md)

Trabalho (EP) da disciplina de **Introdução à Compiladores**. O `cobolc` é um compilador, escrito em Go, de COBOL em formato fixo (*fixed format*) para **assembly MIPS**, que roda no simulador **MARS**. Ele segue a especificação do curso (*Especificação Textual do Compilador COBOL*) e faz todas as fases: análise léxica, sintática, semântica e geração do código final, sem representação intermediária.

---

## Sumário

- [O que o programa faz](#o-que-o-programa-faz)
- [Como usar](#como-usar)
- [Arquitetura](#arquitetura)
- [Análise léxica](#análise-léxica)
- [Análise sintática e semântica](#análise-sintática-e-semântica)
- [Geração de MIPS](#geração-de-mips)
- [Decisões de projeto](#decisões-de-projeto)
- [Testes](#testes)
- [Limitações](#limitações)
- [Estrutura de pastas](#estrutura-de-pastas)
- [Licença](#licença)

---

## O que o programa faz

Dado um arquivo COBOL, o `cobolc`:

1. **Pré-processa** `COPY nome.` e `COPY nome REPLACING ==a== BY ==b==.`, expandindo o copybook (procurado na pasta do fonte e em `-I`).
2. **Gera o fluxo de tokens**, respeitando o layout de colunas, e reporta os erros léxicos.
3. **Analisa a sintaxe** das 4 divisões e dos comandos, reportando todos os erros de sintaxe encontrados.
4. **Analisa a semântica**: tabela de símbolos e as 4 checagens do §4 da especificação.
5. **Liga os subprogramas** chamados por `CALL 'NOME'`: procura `NOME.cbl`/`NOME.cob` na pasta do fonte e em `-I`, compila cada um e coloca tudo no mesmo `.asm`.
6. **Gera o `.asm` em MIPS**, que o MARS executa com a mesma saída do GnuCOBOL.

Se qualquer fase tiver erro, o programa mostra a lista (linha, coluna e mensagem), **não gera o `.asm`** e sai com código 1.

---

## Como usar

### Requisitos

- Go **1.26** ou superior.
- Para executar o resultado: Java e o **MARS** (`Mars4_5.jar`).
- Para os testes: `cobc` (GnuCOBOL 3.2) e o MARS em `tools/mars/Mars4_5.jar`.

### Compilar e executar

```bash
go build -o cobolc ./cmd/cobolc
./cobolc tests/input_programs/CAIXAREG.cbl            # grava outputs/CAIXAREG.asm
java -jar Mars4_5.jar nc sm outputs/CAIXAREG.asm
```

O `.asm` é gravado em `outputs/<nome do fonte>.asm` (na pasta de onde você roda). `-asm nome.asm`, sem pasta, também vai para `outputs/`; com pasta (`-asm /tmp/x.asm`) fica onde você mandar.

| Flag | Descrição |
|---|---|
| `-asm <arquivo.asm>` | Destino do código MIPS (sem pasta, grava em `outputs/`). |
| `-o <arquivo.txt>` | Grava o relatório completo (fluxo de tokens, erros de COPY, léxicos, sintáticos e semânticos). É gravado mesmo com erros. |
| `-tokens` | Imprime o fluxo de tokens no terminal (por padrão só aparecem os erros e o resultado). |
| `-I <pasta>` | Pasta extra para procurar copybooks e subprogramas (pode repetir). |
| `-debug` | Inclui as linhas de depuração (coluna 7 = `D`). Sem a flag, elas são ignoradas como comentário. |

**Código de saída:** `0` se compilou; `1` se houve erro em qualquer fase ou falha ao ler/gravar arquivos.

### Executar no MARS

O código usa só as syscalls 4, 8, 10, 11, 13, 14, 15, 16, 17, 30 e 43. Para saída idêntica ao GnuCOBOL (bytes acentuados), rode com:

```bash
java -Dfile.encoding=ISO-8859-1 -Dstdout.encoding=ISO-8859-1 -jar Mars4_5.jar nc me sm saida.asm < entrada.txt
```

`me` manda as mensagens do MARS para o stderr; sem isso, ele acrescenta uma linha em branco ao fim da saída.

**Arquivos de dados em outra pasta:** o nome do arquivo está fixo no COBOL (`'CADASTRO2.dat'`). Para o programa achar (e gravar) os arquivos numa pasta qualquer, sem dar `cd`, passe a pasta (ou o caminho do próprio arquivo) depois do `.asm` com `pa`:

```bash
java -Dfile.encoding=ISO-8859-1 -Dstdout.encoding=ISO-8859-1 -jar Mars4_5.jar nc me sm outputs/BUSCA01A.asm pa tests/data/BUSCA01A < entrada.txt
```

Nome relativo no COBOL é procurado nessa pasta (que precisa existir) e o que o programa criar ou regravar fica nela; nome absoluto não muda; sem `pa`, vale a pasta atual. `pa` aceita também o caminho do **arquivo** (`pa /qualquer/lugar/ESTOQUE.dat`): o programa lê e grava nesse arquivo quando ele tem o nome do COBOL ou quando o programa usa um arquivo só (então qualquer nome serve); os outros arquivos do programa ficam na pasta dele. Equivale ao `COB_FILE_PATH` do GnuCOBOL. Os dados de partida de cada programa que lê arquivo estão em `tests/data/<PROGRAMA>/`; programas que gravam alteram o que você passar, então copie a pasta antes.

Atalho que compila, prepara os dados e executa: `scripts/demo.sh [-i] [-d pasta-ou-arquivo] PROGRAMA` (`-i` lê do teclado; sem `-d` trabalha numa cópia descartável em `/tmp/demo/<PROGRAMA>`; com `-d` grava na pasta ou no arquivo que você indicar).

---

## Arquitetura

```
fonte .cob/.cbl ─► preprocess ─► lexer ─► parser ─► semantic ─► codegen/mips ─► .asm
                   (COPY)         tokens    AST      símbolos      + runtime
```

| Pacote | Papel |
|---|---|
| `cmd/cobolc` | Ponto de entrada: flags, orquestração das fases, relatório. |
| `internal/source` | Leitura do arquivo fonte. |
| `internal/preprocess` | Expansão de `COPY`. |
| `internal/token`, `internal/lexer` | Tokens e análise léxica (`TokenStream`: tokens em ordem + erros). |
| `internal/diagnostic` | Erros com as severidades do §6 (`I`, `W`, `E`, `S`). |
| `internal/ast` | Nós da árvore sintática: dados, comandos, expressões, condições. |
| `internal/parser` | Análise sintática por descida recursiva, com recuperação por sentença. |
| `internal/semantic` | PIC, tabela de símbolos, layout de memória e checagens do §4. |
| `internal/codegen/mips` | Gerador de MIPS e `runtime/*.s` (rotinas embutidas com `go:embed`). |
| `internal/report` | Relatório em texto (terminal e `.txt`). |

---

## Análise léxica

### Layout de colunas (§2.1)

| Colunas | Área | Tratamento |
|---|---|---|
| 1–6 | Sequência | Ignorada. |
| 7 | Indicador | `*` ou `/` = comentário · `-` = continuação · `D` = depuração · espaço = linha normal. Outro caractere é erro. |
| 8–72 | Áreas A e B | Lidas como código. |
| 73–80 | Programa | Ignorada. |

A continuação vale para **literais** e para **palavras** partidas no fim da coluna 72 (`T` + `-AB-TRABALHADOR` = `TAB-TRABALHADOR`).

### Categorias de token

`KEYWORD`, `IDENT`, `NUMBER`, `STRING`, `PICTURE-STRING`, `OPERATOR`, `PERIOD`, `COMMA`, `SEMICOLON`, `LPAREN`, `RPAREN` e `EOF`. Os verbos e cláusulas que a especificação não lista (`ADD`, `INSPECT`, `SEARCH`…) saem como `IDENT` e são reconhecidos pelo parser.

### Erros léxicos

Todos `E`, no formato `[E] linha L, col C: mensagem`: caractere inválido, `_` fora do nome do programa, literal não terminado, continuação sem aspa, identificador com mais de 30 caracteres ou com hífen no início/fim, número com dois pontos decimais, indicador inválido na coluna 7 e **marcador de conflito de merge do git**. O texto livre dos parágrafos `AUTHOR`, `INSTALLATION`, `DATE-WRITTEN`, `DATE-COMPILED`, `SECURITY` e `REMARKS` (IDENTIFICATION) não gera erro de caractere inválido.

---

## Análise sintática e semântica

### Sintaxe

Reconhece `IDENTIFICATION` (inclusive `AUTHOR`, `REMARKS`…), `ENVIRONMENT` (`SPECIAL-NAMES`, `SELECT`), `DATA` (`FD`, níveis `01`–`49` e `77`, `PIC`, `VALUE(S)`, `OCCURS`, `INDEXED BY`, `USAGE`) e `PROCEDURE` com seções e parágrafos. Comandos: `DISPLAY`, `ACCEPT`, `MOVE`, `ADD`, `SUBTRACT`, `MULTIPLY`, `DIVIDE`, `COMPUTE` (com `GIVING`, `REMAINDER`, `ON SIZE ERROR`), `IF/ELSE` (com ou sem `END-IF`), `EVALUATE`, `PERFORM` (simples, `UNTIL`, `THRU`, `VARYING` e em linha com `END-PERFORM`), `INITIALIZE` (com `REPLACING`), `GO TO`, `SET` (inclusive `TO TRUE`), `SEARCH`/`SEARCH ALL`, `INSPECT`, `UNSTRING`, `CALL`, `OPEN`, `CLOSE`, `READ`, `WRITE`, `START`, `STOP RUN`, `GOBACK`, `EXIT` (`PERFORM`, `PARAGRAPH`, `SECTION`, `PROGRAM`), `CONTINUE`, `MOVE CORRESPONDING`, `ACCEPT ... FROM DATE/TIME/DAY` e as funções `UPPER-CASE`, `REVERSE`, `MOD`, `INTEGER`, `ORD`, `LENGTH`, `INTEGER-OF-DATE` e `RANDOM`; dados com `REDEFINES`, nível 88 e `COMP`. Expressões com `**`, `* /`, `+ -`; condições com `AND/OR/NOT`, relacionais por símbolo ou palavra (`EQUAL`, `GREATER`…), condição abreviada e `IS NUMERIC`.

### Semântica (§4)

| Checagem | Mensagem de exemplo |
|---|---|
| `MOVE` de `PIC A` para `PIC 9` | `MOVE inválido: item alfabético (PIC A) não pode ser movido para o item numérico 'NUM'` |
| Identificador duplicado, referência ambígua (resolvida com `OF`) | `identificador 'CONT' declarado mais de uma vez no mesmo escopo` · `referência ambígua a 'CAMPO'; qualifique com OF` |
| Destino de `PERFORM`/`GO TO` inexistente | `parágrafo ou seção 'FALTA' não declarado na PROCEDURE DIVISION` |
| Operação de arquivo sem `SELECT` e `FD` | `arquivo 'X' não declarado em FILE-CONTROL (SELECT)` · `arquivo 'Y' sem descritor FD na FILE SECTION` |

Também são verificados: identificador não declarado, subscritos faltando ou sobrando, `SEARCH` sem `INDEXED BY` e `VALUE` incompatível com o `PIC`.

---

## Geração de MIPS

- **Dados:** um bloco estático com a imagem inicial calculada em compilação (`VALUE`, zeros nos numéricos, espaços nos textos). Grupos, `OCCURS` e subscritos viram `base + (i-1)*tamanho`.
- **Números:** guardados como dígitos ASCII, como no COBOL (`DISPLAY`), com sinal por *overpunch*. A aritmética usa vetores de 40 dígitos decimais: soma, subtração, multiplicação, divisão longa (truncada), potência com expoente inteiro. Sem ponto flutuante, sem limite de 32 bits.
- **`PERFORM`:** pilha de retorno em software; cada fim de parágrafo ou seção testa o topo. Funciona com recursão e com seções.
- **`ON SIZE ERROR`:** destino intacto no estouro; sem a cláusula, os dígitos altos são truncados.
- **Máscaras editadas:** `PIC -ZZZZZZZZZ9.99`, `ZZZ.ZZZ.ZZZ,ZZ` (com `DECIMAL-POINT IS COMMA`), `Z`, `*`, `9`, `+`, `-`, `CR`, `DB`, `B`, `0`, `/`, `$` e separadores.
- **Arquivos:** `SEQUENTIAL` (registros fixos), `LINE SEQUENTIAL` e `INDEXED` (tabela em memória com busca pela chave, gravada no `CLOSE`), com `FILE STATUS` 00, 10, 22, 23, 34, 35, 37, 41, 42, 47 e 48.
- **`INSPECT`:** `TALLYING`, `REPLACING` e `CONVERTING`, com `BEFORE`/`AFTER INITIAL`.

---

## Decisões de projeto

| Decisão | Motivo |
|---|---|
| Implementação em **Go** | Performance. |
| Backend **MIPS (MARS)** | Recomendação do professor, por simplicidade. Substitui o C previsto no §5. |
| Lexer e parser escritos à mão | Boa parte das regras depende de coluna e de contexto. |
| Palavras COBOL contextuais no parser | Mantém o léxico estável e evita reservar nomes como `NAME`. |
| `_` só no nome do programa | O §2.2 não prevê `_`, mas três exemplos o usam em `PROGRAM-ID`. |
| Categoria `OPERATOR` | O §2.2 só lista `. , ; ( )`, mas os exemplos usam `=`, `>`, `**`. |
| Continuação de palavra | Sem ela, `TAB-TRABALHADOR` (`tests/error_programs/prog004_folha_pgto_erros.cob`) não existiria. |
| Não diferencia maiúsculas de minúsculas | Padrão COBOL; literais são preservados. |
| Linhas `D` ignoradas; `-debug` as inclui | Padrão COBOL. |
| Saídas de referência do **GnuCOBOL** (dialeto padrão do `cobc`) | Fonte de verdade para `DISPLAY` de campos numéricos (ponto decimal e sinal na frente), `ACCEPT` numérico e arquivos. O dialeto `-std=ibm` não serve: deixa o armazenamento sem `VALUE` com bytes nulos. |
| `CAD0005A` com o conflito de merge resolvido | O fonte tinha `<<<<<<< HEAD`/`=======`/`>>>>>>>` nas linhas 97–101; ficou o lado `HEAD` (os dois lados eram o mesmo `DISPLAY`, mudava só um espaço). O erro continua coberto por `tests/lexical_programs/lex002_conflito_merge.cob`. |
| `COPY002A.cpy` original | Substitui o copybook que tinha sido inferido do uso; vem do repositório COBOL Dicas (`inputs/codigo_fonte_cobol`). |
| `.asm` em `outputs/` | Separa o que é gerado do que é versionado; a pasta é a do diretório atual e o git ignora o conteúdo. |
| Arquivos de dados pelo `pa` do MARS | O MARS não lê variáveis de ambiente; os argumentos do programa (`pa`) fazem o papel do `COB_FILE_PATH`, sem `cd`. O arquivo passado vale para ler e para gravar, para o programa não salvar em outro lugar. |

---

## Testes

Os programas de validação estão em `tests/input_programs/` (8 `.cbl` do repositório COBOL Dicas e 2 copybooks) e `tests/feature_programs/` (programas curtos por recurso). Os fontes do COBOL Dicas completos ficam em `inputs/codigo_fonte_cobol/`. Entradas em `tests/stdin/` e `tests/smoke/`, dados de partida dos programas que leem arquivo em `tests/data/<PROGRAMA>/` (34 pastas; boa parte repetida em `tests/smoke/<PROGRAMA>.data/`), saídas esperadas (geradas pelo GnuCOBOL) em `tests/expected/`.

| Script | O que faz |
|---|---|
| `scripts/run-mips-tests.sh [programa]` | Compila cada programa de `tests/programs.txt`, roda no MARS e compara a saída (e os arquivos gerados) com `tests/expected/`; também roda `BUSCA01A` e `CAD0005A` de uma pasta vazia com `pa <pasta de dados>`, e `CAD0005A` e `CAD0004A` com `pa <arquivo>` (o programa lê e grava no arquivo passado). Os `.asm` ficam em `outputs/`. |
| `scripts/run-tests.sh` | Roda o compilador em cada programa e grava o relatório em `tests/outputs/`. |
| `scripts/run-error-tests.sh` | Confere os erros léxicos inseridos (`tests/error_programs/`), os erros semânticos (`tests/semantic_programs/`) e a rejeição dos programas de `tests/rejected.txt`. |
| `scripts/gen-reference.sh` | Regenera `tests/expected/` com o `cobc`, inclusive os casos de erro de execução de `tests/runtime_errors.txt` (saída + mensagem de erro + código). |
| `scripts/scan-fontes.sh [-v]` | Compila todos os fontes de `inputs/codigo_fonte_cobol/` e lista quais passam; sai com 1 se um programa de `tests/fontes_alvo.txt` falhar. |
| `scripts/fuzz-fontes.py N PROGRAMA...` | Fuzz diferencial: N entradas aleatórias por programa, `cobc` × MARS; a saída de um deve ser prefixo da do outro. |
| `scripts/smoke-fontes.sh [-v] [programa]` | Roda cada fonte-alvo no `cobc` e no MARS (mesma entrada, pasta de trabalho própria) e compara saída e código de saída. Entradas em `tests/smoke/`. |
| `scripts/demo.sh [-i] [-d pasta-ou-arquivo] PROGRAMA` | Compila um fonte de `inputs/codigo_fonte_cobol/`, prepara os dados de `tests/data/<PROGRAMA>/` e executa no MARS (`-i` lê do teclado; `-d` grava na pasta ou no arquivo indicado, em vez de numa cópia em `/tmp/demo`). |

Resultado atual: **27/27** programas e cenários com saída idêntica à do GnuCOBOL (5 deles abortam com a mesma mensagem e código de saída; os demais incluem a execução de outra pasta com `pa`); **7/7** programas com erros léxicos detectados; **14/14** rejeições esperadas; **2/2** programas aceitos (texto livre e `COPY REPLACING`); **74 de 83** fontes do COBOL Dicas compilam (as outras 9: SQL/CICS, tela, arquivo vazio e defeitos que o próprio `cobc` rejeita); o smoke executa 63 dos fontes nos dois lados sem travamentos, e as 4 diferenças restantes são ncurses e uma hora gravada em arquivo.

| Programa | Recursos |
|---|---|
| `CAD0004A`, `BUSCA01A` | Arquivos sequenciais e de linha, `FILE STATUS` |
| `CAIXAREG`, `CALCMD01` | Decimais, `COMPUTE`, `PERFORM` recursivo |
| `CAD0002A` | `COPY`, `LINKAGE`/`USING`/`GOBACK`, referência por posição `X(i:n)`, `PERFORM VARYING`, `INITIALIZE`, `EVALUATE` com `WHEN LESS`/`GREATER`/`IS NOT NUMERIC`, `INSPECT FUNCTION REVERSE` |
| `CAD0005A` | `PERFORM VARYING` com tabela, `IF` sem `END-IF` dentro do laço, literal continuado na coluna 72, arquivo de linha lido e regravado (duas execuções) |
| `feat001`–`feat013` | Referência por posição, números e `DIVIDE` por zero, erros de arquivo, `REDEFINES`/nível 88/`COMP`, relógio, `UNSTRING`, funções, `CALL` com subprogramas, formato livre e máscaras flutuantes (`tests/feature_programs/`) |

---

## Limitações

- `**` só com expoente inteiro.
- `CALL` só com nome literal e sem `RETURNING`; o subprograma precisa estar em `.cbl`/`.cob` na pasta do fonte ou em `-I`. Sem o fonte, o programa compila e aborta na execução (`libcob: error: module 'X' not found`), como o GnuCOBOL.
- Os argumentos de `CALL` são copiados na ida e na volta (não há memória compartilhada); sem recursão.
- `SCREEN SECTION`, `EXEC SQL/CICS`, `CRT STATUS` e `AT`/`LINE`/`COLUMN` não são suportados e geram erro claro.
- `COMP`, `COMP-3` e `BINARY` são tratados como `DISPLAY` decimal (muda só o tamanho em memória).
- `ACCEPT ... FROM DATE/TIME` usa o fuso do computador que compilou (deslocamento fixo, sem horário de verão).
- `SEARCH ALL` percorre a tabela em sequência (mesmo resultado para chaves únicas); `FUNCTION RANDOM` não reproduz a sequência do GnuCOBOL.
- `LINE SEQUENTIAL`: numa linha maior que o registro, o excesso é descartado (o `cobc` o devolve em registros extras).
- Campo numérico `DISPLAY` com dado que não é dígito (lido de arquivo, por exemplo): `MOVE` e comparação entre campos de mesma `PIC` convertem para número; o `cobc` copia e compara os bytes.
- O arquivo indexado é simulado (até 256 registros) e tem formato próprio, não compatível com ISAM.
- `COPY ... REPLACING` aceita `==pseudo-texto==` e palavras; `LEADING`/`TRAILING`, literais como operando e nome de copybook entre aspas não são suportados.
- O MARS deixa um descritor preso (e bloqueia o nome) quando um `OPEN` falha; o runtime fecha o descritor preso logo depois da falha.
- Erro de arquivo sem `FILE STATUS` encerra o programa como o GnuCOBOL (`libcob: error: ... (status = NN) for file X`, saída 1); o MARS só tem uma saída, então a mensagem vai para a saída padrão.

---

## Estrutura de pastas

```
.
├── cmd/cobolc/              # executável
├── internal/
│   ├── ast/  codegen/mips/  diagnostic/  lexer/  parser/
│   ├── preprocess/  report/  semantic/  source/  token/
│   └── codegen/mips/runtime/   # rotinas MIPS (core, str, num, edit, inspect, file, clock)
├── scripts/                 # run-mips-tests, run-tests, run-error-tests, gen-reference, scan/smoke/fuzz, demo
├── inputs/codigo_fonte_cobol/   # fontes COBOL do professor
├── outputs/                 # .asm gerados (ignorados pelo git)
├── examples/hello.cbl
└── tests/
    ├── input_programs/  stdin/  data/  smoke/  expected/  outputs/
    └── error_programs/  error_outputs/  semantic_programs/  rejected.txt  programs.txt
```

---

## Licença

Distribuído sob a licença MIT. Veja [LICENSE](LICENSE). Os programas de `tests/input_programs/` vêm de [ebasso/cobol-exemplos](https://github.com/ebasso/cobol-exemplos) e mantêm a licença original (`tests/LICENSE`).
