# Gerenciador de Arquivos e Diretórios (`gerenciador.sh`)

Script desenvolvido em **Shell Script (Bash)** para automatizar a administração, consulta e auditoria de arquivos e diretórios em servidores Linux.

* **Instituição:** IFSP - Campus Cubatão
* **Curso:** Análise e Desenvolvimento de Sistemas
* **Disciplina:** Sistemas Operacionais de Servidores
* **Avaliação:** Trabalho Prático 07 — Shell Script

---

## Sobre o Projeto

O `gerenciador.sh` disponibiliza uma interface interativa em modo texto (CLI) que opera em fluxo contínuo, permitindo que funcionários e administradores realizem tarefas rotineiras de organização no sistema de arquivos sem risco de falhas por entradas inválidas ou sobrescrita acidental de dados.

### Funcionalidades Implementadas

1. **Criar Diretório:** Solicita o nome ou caminho da pasta, verifica se o usuário atual possui privilégios de administrador (`root`), valida se o destino já não existe e cria o diretório.
2. **Listar Arquivos e Diretórios:** Valida a existência, o tipo e a permissão de leitura do caminho informado, apresentando todo o conteúdo linha a linha.
3. **Criar Arquivo de Texto:** Solicita o diretório de destino, o nome do arquivo e o conteúdo textual, bloqueando a operação caso a pasta não tenha permissão de escrita ou o arquivo já exista.
4. **Contar Arquivos de um Diretório:** Percorre o diretório informado e contabiliza exclusivamente arquivos regulares, ignorando subdiretórios e links simbólicos.
5. **Relatório do Diretório:** Gera um resumo estatístico contendo o total de arquivos regulares, subdiretórios, arquivos com permissão de execução e arquivos sem permissão de escrita.
6. **Sair:** Encerra o laço de execução do menu principal e exibe os nomes e prontuários dos integrantes do grupo.

---

## Arquitetura e Recursos Técnicos

O código foi estruturado seguindo boas práticas de modularização em Bash, isolando cada operação em funções independentes chamadas por um controlador central (`menu_principal`).

| Recurso | Aplicação no Código |
| :--- | :--- |
| **Variáveis** | Armazenamento de entradas do usuário, caminhos normalizados, estados booleanos e contadores estatísticos. |
| **Funções** | Modularização completa (`criar_diretorio`, `listar_conteudo`, `criar_arquivo`, `contar_arquivos`, `relatorio_diretorio`, `exibir_creditos`, `menu_principal` e `pausar`). |
| **`while` e `select`** | Controle contínuo do menu interativo e leitura linha a linha dos resultados de listagem (`while IFS= read -r`). |
| **`case`** | Roteamento das opções selecionadas pelo usuário e tratamento de entradas inválidas. |
| **`for`** | Iteração sobre os itens de um diretório para contagem e análise de permissões. |
| **`if / else`** | Validações de privilégio (`$EUID`), strings vazias e controle de fluxo. |
| **Testes de Arquivos** | Emprego rigoroso dos operadores `-e` (existência), `-d` (diretório), `-f` (arquivo regular), `-r` (leitura), `-w` (escrita) e `-x` (execução). |

---

## Pré-requisitos

* Sistema operacional **Linux** (Ubuntu, Debian ou equivalente) ou **Windows 10/11 com WSL (Windows Subsystem for Linux)** habilitado.
* Interpretador **GNU Bash** (`#!/bin/bash`).

---

## Como Executar o Projeto

### 1. Clonar o repositório
```bash
git clone https://github.com/seu-usuario/seu-repositorio.git
cd seu-repositorio
```

### 2. Conceder permissão de execução
```bash
chmod +x gerenciador.sh
```

### 3. Executar o script

* **Modo usuário padrão** (testa validações e bloqueio de criação de diretórios sem privilégio administrativo):
  ```bash
  ./gerenciador.sh
  ```

* **Modo administrador (`root`)** (habilita a Opção 1 para criação de diretórios):
  ```bash
  sudo ./gerenciador.sh
  ```

---

## Roteiro Rápido de Testes

Para validar rapidamente as operações de listagem, contagem e relatório de permissões, crie um ambiente controlado no terminal antes de iniciar o menu:

```bash
mkdir -p teste_dir/subpasta
touch teste_dir/normal.txt teste_dir/executavel.sh teste_dir/somente_leitura.txt
chmod +x teste_dir/executavel.sh
chmod -w teste_dir/somente_leitura.txt
```

Ao informar `teste_dir` nas opções do menu, o relatório deverá contabilizar **3 arquivos regulares**, **1 subdiretório**, **1 arquivo executável** e **1 arquivo sem permissão de escrita**.

---

## Integrantes do Grupo

* **Gabriel Aurélio Alves Rodrigues Batalha
* **Igor Cristiano Bezerra
* **Pedro Matias dos Santos Neto
* **Yuri Santana Santos Mendes