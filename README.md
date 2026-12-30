# renomeador-nfe
Este repositório contém o código que criei para renomear arquivos automaticamente. Fiz isso porque, no trabalho, preciso escanear e organizar de 200 a 300 notas fiscais de venda de pedidos entregues numa pasta compartilhada toda semana; para reduzir o trabalho manual, este script renomeia cada nota com o número da NF e o número da PO (pedido de compra).

## Como funciona
- **Número da NF**: lido do código de barras (chave de acesso, validada pelo dígito verificador). Se falhar, usa OCR na chave impressa ou no "Nº:" do cabeçalho.
- **Número da PO**: OCR só no quadro "Dados Adicionais" (rodapé). A PO é lida várias vezes, com tratamentos de imagem diferentes, e vence o número mais votado; se as leituras não concordarem, fica `undefined` (melhor que um número errado).
- O arquivo é renomeado para `NF 12345 PO 500123.pdf`. Se não achar algo, fica `undefined`. Se as leituras da PO divergirem, o nome ganha `conferir` no final (ex.: `NF 12346 PO 500456 conferir.pdf`) pra você conferir na mão. Se o nome já existir, adiciona `(2)`, `(3)`...
- Cada execução grava o resultado (e erros) em `scan_log.txt`, na mesma pasta do script.

## Uso
Os PDFs precisam estar na mesma pasta do `scan.py`.

- `python scan.py` → renomeia os `doc*.pdf` gerados pelo scanner (o `rodar.vbs` faz isso).
- `python scan.py refazer` → tenta de novo os arquivos que ficaram com `undefined` no nome.
- `python scan.py auditar` → lê de novo todas as notas já renomeadas (`NF *.pdf`) e gera a planilha `auditoria.csv` com as que não batem com o nome. Não renomeia nada. Leva uns 5 a 6 segundos por nota.

## Instalação (Windows 64 bits)
Siga na ordem. No final há um [checklist](#8-checklist-para-cada-computador) para conferir tudo.

**Antes de começar:** nesta página do GitHub, clique em **Code > Download ZIP** e extraia. Coloque os arquivos numa pasta definitiva, por exemplo `Documentos\Digitalizados`. O `scan.py` e o `rodar.vbs` precisam ficar juntos, e é nessa mesma pasta que o scanner vai salvar as notas.

### 1. Python
1. Baixe em https://www.python.org/downloads/ e instale (testado com o Python 3.14, 64 bits).
2. Se o instalador mostrar a opção de adicionar o Python ao **PATH**, marque.
3. Abra um PowerShell **novo** e confira:

```powershell
python --version
```

Deve aparecer algo como `Python 3.14.x`. Se der "não reconhecido" ou abrir a Microsoft Store, o Python não está no PATH: rode o instalador de novo e marque essa opção.

### 2. Bibliotecas do Python
Abra a pasta do projeto no Explorador de Arquivos, clique na barra de endereço, digite `powershell` e aperte Enter. Depois rode:

```powershell
python -m pip install -r requirements.txt
```

O pip instala **só** as bibliotecas do Python. Os programas dos passos 3, 4 e 5 precisam ser instalados separadamente.

### 3. Visual C++ Redistributable 2013 x64
O `pyzbar` (leitor do código de barras) precisa dele. Abra https://learn.microsoft.com/cpp/windows/latest-supported-vc-redist, procure a seção do **Visual Studio 2013** e instale o `vcredist_x64.exe`. Tem que ser a versão 2013: as mais novas não substituem.

### 4. Tesseract (OCR)
1. Baixe a versão testada, [Tesseract 5.5.6](https://github.com/tesseract-ocr/tesseract/releases/download/5.5.6/tesseract-ocr-w64-setup-5.5.6.20261219.exe). Versões novas ficam em https://github.com/tesseract-ocr/tesseract/releases.
2. O instalador não é assinado, então o Windows pode exibir um aviso. Confira se o arquivo veio do link acima e clique em **Mais informações > Executar assim mesmo**.
3. Mantenha a pasta `C:\Program Files\Tesseract-OCR`.
4. Na escolha dos componentes, marque o idioma **Portuguese**.
5. Abra o PowerShell, cole o comando abaixo, aperte Enter e confira se `por` aparece na lista de idiomas:

```powershell
& "C:\Program Files\Tesseract-OCR\tesseract.exe" --list-langs
```

Se `por` não aparecer, baixe o [por.traineddata](https://github.com/tesseract-ocr/tessdata/raw/main/por.traineddata) e coloque em `C:\Program Files\Tesseract-OCR\tessdata` (o Windows pede permissão de administrador).

### 5. Scanner
Funciona com **qualquer marca** (Epson, HP, Brother, Canon...), desde que o scanner salve em PDF na pasta do projeto. No site de suporte do fabricante, pesquise pelo modelo da sua impressora e instale os drivers e o programa de digitalização.

Os nomes dos menus mudam conforme a marca e a versão. Configure o programa para chegar neste resultado:

| Configuração | Valor |
| --- | --- |
| Pasta de destino | a pasta onde está o `scan.py` |
| Prefixo do nome do arquivo | `doc` (se o programa não deixar mudar, veja o passo 8) |
| Numeração | 3 dígitos, começando em 001 (`doc001.pdf`, `doc002.pdf`...) |
| Formato | PDF |
| Resolução | 300 DPI (a usada nos testes) |
| Cor | preto e branco (PB): a leitura fica mais precisa e os arquivos, até 3x mais leves. O colorido é melhor de ver, mas pesa mais e tende a deixar o script mais impreciso |
| Páginas | um PDF para cada nota: o script só lê a **primeira página** |

**Exemplo (Epson M3170, a usada nos testes):** instale o driver, o **Epson Scan 2** (para digitalizar pelo computador) e o **Epson Event Manager** (para digitalizar pelo botão da impressora), e use os valores da tabela nos dois.

Digitalize uma folha e confira se o `doc001.pdf` apareceu ao lado do `scan.py`.

### 6. Teste
Faça o primeiro teste pelo PowerShell, porque assim o erro fica visível. Com uma **cópia** de uma nota chamada `doc001.pdf` na pasta do projeto, abra o PowerShell nessa pasta (como no passo 2) e rode:

```powershell
python scan.py
```

O script não mostra nada na tela quando dá certo: confira se o arquivo foi renomeado. O resultado de cada nota fica no `scan_log.txt`, na mesma pasta do script:

```powershell
Get-Content scan_log.txt -Encoding UTF8 -Tail 30
```

Se funcionou, é só dar dois cliques no `rodar.vbs` no dia a dia.

### 7. Erros comuns
Se algo falhar, rode `python scan.py` pelo PowerShell e olhe também o `scan_log.txt`. Falta de biblioteca ou de DLL aparece **só no PowerShell**, porque acontece antes de o log começar.

| O que acontece | Causa provável | Solução |
| --- | --- | --- |
| A janela abre e fecha sem renomear | Caminho errado, erro no Python ou nenhum `doc*.pdf` na pasta (o `scan_log.txt` mostra `nenhum arquivo doc*.pdf encontrado`) | Rode pelo PowerShell e confira a pasta e o nome dos PDFs (passos 5 e 6) |
| `No module named ...` | Falta uma biblioteca | Passo 2 |
| `Could not find module` com `libiconv.dll` ou `libzbar-64.dll` | Falta o Redistributable 2013 x64 | Passo 3 |
| `tesseract is not installed` | Tesseract ausente ou em outra pasta | Passo 4 |
| `Failed loading language 'por'` | Falta o idioma português | Passo 4, itens 4 e 5 |

### 8. Checklist para cada computador
O que pode precisar de ajuste:
- **Tesseract em outra pasta:** mude a linha `TESSERACT = ...` no começo do `scan.py`.
- **Scanner com outro prefixo:** mude o prefixo no programa do scanner ou a linha `PADRAO_SCANNER = ...` no `scan.py`.
- **Projeto em outra pasta:** o código não precisa mudar, mas atualize a pasta de destino no programa do scanner.

Confira:
- [ ] `python --version` mostra a versão do Python
- [ ] `python -m pip install -r requirements.txt` terminou sem erro
- [ ] Visual C++ Redistributable **2013 x64** instalado
- [ ] Tesseract em `C:\Program Files\Tesseract-OCR`
- [ ] `por` aparece no `--list-langs`
- [ ] `scan.py` e `rodar.vbs` estão na mesma pasta
- [ ] O scanner salva nessa pasta como `doc001.pdf`, `doc002.pdf`...
- [ ] `python scan.py` renomeou uma nota de teste
- [ ] `rodar.vbs` renomeou uma nota de teste

### 9. Usando o Claude Code (opcional)
O [Claude Code](https://code.claude.com/docs) pode conferir a instalação por você. Ele precisa rodar no próprio computador, não na versão web. Com o Claude Code e o [Git](https://git-scm.com/downloads/win) instalados:

1. Abra o menu Iniciar, digite `PowerShell` e aperte Enter.
2. Na janela que abrir, digite estes comandos, um de cada vez, apertando Enter depois de cada um. Eles baixam o projeto, entram na pasta dele e abrem o Claude Code:

```powershell
git clone https://github.com/DevAbraaoLucas/renomeador-nfe.git
cd renomeador-nfe
claude
```

3. Com o Claude Code aberto, cole este pedido:

> Leia o README e confira se este computador está pronto para rodar o projeto: Python no PATH, bibliotecas do requirements.txt, Visual C++ Redistributable 2013 x64, Tesseract, idioma português e caminhos. Não instale nem altere nada ainda, e não rode o scan.py, porque ele renomeia arquivos. Primeiro me diga o que está certo e o que falta.

## Privacidade
Notas fiscais (`*.pdf`), `scan_log.txt` e `auditoria.csv` estão no `.gitignore`. Não envie esses arquivos para o GitHub.
