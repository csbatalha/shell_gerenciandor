#!/bin/bash
# ==============================================================================
# Trabalho Prático 07 - Shell Script (Sistemas Operacionais de Servidores)
# Instituição: IFSP - Campus Cubatão
# Descrição: Gerenciador interativo de arquivos e diretórios para servidor Linux
# ==============================================================================

# ------------------------------------------------------------------------------
# Função auxiliar: pausar
# Aguarda interação do usuário antes de limpar a tela e retornar ao menu.
# ------------------------------------------------------------------------------
pausar() {
    echo ""
    read -r -p "Pressione [ENTER] para voltar ao menu principal..."
}

# ------------------------------------------------------------------------------
# Opção 1: criar_diretorio
# Cria um novo diretório somente se o usuário atual for root e a pasta não existir.
# ------------------------------------------------------------------------------
criar_diretorio() {
    local nome_dir=""

    echo ""
    echo "--- [1] CRIAR DIRETÓRIO ---"
    read -r -p "Informe o nome ou caminho do diretório a ser criado: " nome_dir

    # 1. Validação de entrada vazia
    if [[ -z "$nome_dir" ]]; then
        echo "[ERRO] O nome do diretório não pode ficar em branco."
        pausar
        return 1
    fi

    # 2. Verificação de privilégio administrativo (root)
    if [[ "$EUID" -ne 0 ]]; then
        echo "[ACESSO NEGADO] Apenas o usuário administrador (root) pode criar diretórios."
        echo "Dica: Execute o script utilizando 'sudo ./gerenciador.sh'."
        pausar
        return 1
    fi

    # 3. Verificação se o caminho/diretório já existe (-e e -d)
    if [[ -e "$nome_dir" || -d "$nome_dir" ]]; then
        echo "[AVISO] Não é possível criar '$nome_dir': o caminho ou diretório já existe."
        pausar
        return 1
    fi

    # 4. Criação do diretório
    if mkdir -p "$nome_dir" 2>/dev/null; then
        echo "[SUCESSO] Diretório '$nome_dir' criado com sucesso."
    else
        echo "[ERRO] Falha ao criar o diretório '$nome_dir'. Verifique o caminho informado."
    fi

    pausar
}

# ------------------------------------------------------------------------------
# Opção 2: listar_conteudo
# Valida o diretório e lista seu conteúdo utilizando leitura linha a linha (while).
# ------------------------------------------------------------------------------
listar_conteudo() {
    local diretorio=""
    local linha=""
    local total_linhas=0

    echo ""
    echo "--- [2] LISTAR ARQUIVOS E DIRETÓRIOS ---"
    read -r -p "Informe o caminho do diretório: " diretorio

    # 1. Validação de entrada vazia
    if [[ -z "$diretorio" ]]; then
        echo "[ERRO] Nenhum caminho foi informado."
        pausar
        return 1
    fi

    # 2. Verifica se o caminho existe (-e)
    if [[ ! -e "$diretorio" ]]; then
        echo "[ERRO] O caminho '$diretorio' não existe."
        pausar
        return 1
    fi

    # 3. Verifica se corresponde a um diretório (-d)
    if [[ ! -d "$diretorio" ]]; then
        echo "[ERRO] O caminho '$diretorio' não é um diretório válido."
        pausar
        return 1
    fi

    # 4. Verifica permissão de leitura (-r)
    if [[ ! -r "$diretorio" ]]; then
        echo "[ERRO] Permissão de leitura negada para o diretório '$diretorio'."
        pausar
        return 1
    fi

    echo ""
    echo "Conteúdo de '$diretorio':"
    echo "-------------------------------------------------------"

    # Leitura de resultados da listagem utilizando estrutura while
    while IFS= read -r linha; do
        echo "  $linha"
        ((total_linhas++))
    done < <(ls -la "$diretorio" 2>/dev/null)

    echo "-------------------------------------------------------"
    echo "Total de entradas listadas: $total_linhas"

    pausar
}

# ------------------------------------------------------------------------------
# Opção 3: criar_arquivo
# Cria um arquivo de texto dentro de um diretório válido e com permissão de escrita.
# ------------------------------------------------------------------------------
criar_arquivo() {
    local diretorio=""
    local nome_arquivo=""
    local conteudo=""
    local caminho_completo=""

    echo ""
    echo "--- [3] CRIAR ARQUIVO DE TEXTO ---"
    read -r -p "Informe o diretório onde o arquivo será criado: " diretorio

    if [[ -z "$diretorio" ]]; then
        echo "[ERRO] O diretório de destino não pode ficar em branco."
        pausar
        return 1
    fi

    # Valida existência (-e) e tipo diretório (-d)
    if [[ ! -e "$diretorio" ]]; then
        echo "[ERRO] O diretório '$diretorio' não existe."
        pausar
        return 1
    fi

    if [[ ! -d "$diretorio" ]]; then
        echo "[ERRO] O caminho '$diretorio' não é um diretório válido."
        pausar
        return 1
    fi

    # Valida permissão de escrita no diretório (-w)
    if [[ ! -w "$diretorio" ]]; then
        echo "[ERRO] Você não possui permissão de escrita no diretório '$diretorio'."
        pausar
        return 1
    fi

    read -r -p "Informe o nome do arquivo (ex: notas.txt): " nome_arquivo

    if [[ -z "$nome_arquivo" ]]; then
        echo "[ERRO] O nome do arquivo não pode ficar em branco."
        pausar
        return 1
    fi

    if [[ "$nome_arquivo" == */* ]]; then
        echo "[ERRO] Informe apenas o nome do arquivo, sem barras de caminho."
        pausar
        return 1
    fi

    # Normaliza barra final do diretório e monta o caminho completo
    caminho_completo="${diretorio%/}/$nome_arquivo"

    # Verifica se o arquivo já existe (-e e -f)
    if [[ -e "$caminho_completo" || -f "$caminho_completo" ]]; then
        echo "[AVISO] O arquivo '$caminho_completo' já existe. Operação cancelada para evitar sobrescrita."
        pausar
        return 1
    fi

    read -r -p "Digite o conteúdo de texto do arquivo: " conteudo

    # Cria o arquivo e grava o conteúdo informado
    if printf "%s\n" "$conteudo" > "$caminho_completo" 2>/dev/null; then
        echo "[SUCESSO] Arquivo '$caminho_completo' criado com sucesso."
    else
        echo "[ERRO] Não foi possível criar o arquivo '$caminho_completo'."
    fi

    pausar
}

# ------------------------------------------------------------------------------
# Opção 4: contar_arquivos
# Percorre um diretório com estrutura 'for' e conta apenas arquivos regulares.
# ------------------------------------------------------------------------------
contar_arquivos() {
    local diretorio=""
    local item=""
    local contador=0

    echo ""
    echo "--- [4] CONTAR ARQUIVOS DE UM DIRETÓRIO ---"
    read -r -p "Informe o caminho do diretório: " diretorio

    if [[ -z "$diretorio" ]]; then
        echo "[ERRO] Nenhum caminho foi informado."
        pausar
        return 1
    fi

    # Valida existência (-e), tipo diretório (-d) e permissão de leitura (-r)
    if [[ ! -e "$diretorio" ]]; then
        echo "[ERRO] O caminho '$diretorio' não existe."
        pausar
        return 1
    fi

    if [[ ! -d "$diretorio" ]]; then
        echo "[ERRO] O caminho '$diretorio' não corresponde a um diretório."
        pausar
        return 1
    fi

    if [[ ! -r "$diretorio" ]]; then
        echo "[ERRO] Permissão de leitura negada no diretório '$diretorio'."
        pausar
        return 1
    fi

    # Percorre os itens utilizando obrigatoriamente a estrutura 'for'
    for item in "${diretorio%/}"/*; do
        # Ignora o literal '*' caso o diretório esteja vazio
        if [[ -e "$item" ]]; then
            # Contabiliza somente arquivos regulares (-f), ignorando diretórios e links
            if [[ -f "$item" && ! -L "$item" ]]; then
                ((contador++))
            fi
        fi
    done

    echo ""
    echo "Diretório analisado: $diretorio"
    echo "Total de arquivos regulares encontrados: $contador"

    pausar
}

# ------------------------------------------------------------------------------
# Opção 5: relatorio_diretorio
# Gera estatísticas detalhadas de arquivos, subdiretórios e permissões (-x e -w).
# ------------------------------------------------------------------------------
relatorio_diretorio() {
    local diretorio=""
    local item=""
    local qtd_arquivos=0
    local qtd_subdiretorios=0
    local qtd_executaveis=0
    local qtd_sem_escrita=0

    echo ""
    echo "--- [5] RELATÓRIO DO DIRETÓRIO ---"
    read -r -p "Informe o caminho do diretório: " diretorio

    if [[ -z "$diretorio" ]]; then
        echo "[ERRO] Nenhum caminho foi informado."
        pausar
        return 1
    fi

    # Valida existência (-e), tipo diretório (-d) e permissão de leitura (-r)
    if [[ ! -e "$diretorio" ]]; then
        echo "[ERRO] O caminho '$diretorio' não existe."
        pausar
        return 1
    fi

    if [[ ! -d "$diretorio" ]]; then
        echo "[ERRO] O caminho '$diretorio' não corresponde a um diretório."
        pausar
        return 1
    fi

    if [[ ! -r "$diretorio" ]]; then
        echo "[ERRO] Permissão de leitura negada no diretório '$diretorio'."
        pausar
        return 1
    fi

    # Percorre todos os elementos do diretório com estrutura 'for'
    for item in "${diretorio%/}"/*; do
        if [[ -e "$item" ]]; then
            if [[ -d "$item" && ! -L "$item" ]]; then
                ((qtd_subdiretorios++))
            elif [[ -f "$item" && ! -L "$item" ]]; then
                ((qtd_arquivos++))

                # Verifica permissão de execução (-x)
                if [[ -x "$item" ]]; then
                    ((qtd_executaveis++))
                fi

                # Verifica ausência de permissão de escrita (! -w)
                if [[ ! -w "$item" ]]; then
                    ((qtd_sem_escrita++))
                fi
            fi
        fi
    done

    echo ""
    echo "======================================================="
    echo " RELATÓRIO DO DIRETÓRIO: $diretorio"
    echo "======================================================="
    echo " - Quantidade de arquivos regulares:          $qtd_arquivos"
    echo " - Quantidade de subdiretórios:               $qtd_subdiretorios"
    echo " - Arquivos com permissão de execução (-x):   $qtd_executaveis"
    echo " - Arquivos sem permissão de escrita (! -w):  $qtd_sem_escrita"
    echo "======================================================="

    pausar
}

# ------------------------------------------------------------------------------
# Opção 6: exibir_creditos
# Exibe os integrantes do grupo (nome e prontuário) antes de encerrar o programa.
# ------------------------------------------------------------------------------
exibir_creditos() {
    echo ""
    echo "======================================================="
    echo "          ENCERRANDO O GERENCIADOR DE ARQUIVOS         "
    echo "======================================================="
    echo " Disciplina: Sistemas Operacionais de Servidores"
    echo " Instituição: IFSP - Campus Cubatão"
    echo "-------------------------------------------------------"
    echo " Integrantes do Grupo:"
    echo " 1. Gabriel Aurélio Alves Rodrigues Batalha - Prontuário: [INSIRA AQUI]"
    echo " 2. [Nome Completo do Integrante 2]         - Prontuário: [INSIRA AQUI]"
    echo " 3. [Nome Completo do Integrante 3]         - Prontuário: [INSIRA AQUI]"
    echo " 4. [Nome Completo do Integrante 4]         - Prontuário: [INSIRA AQUI]"
    echo "======================================================="
    echo "Programa finalizado."
    exit 0
}

# ------------------------------------------------------------------------------
# Controlador Principal: menu_principal
# Utiliza 'while' + 'select' + 'case' para manter o menu contínuo e resiliente.
# ------------------------------------------------------------------------------
menu_principal() {
    local continuar=true
    local executou_acao=false
    local opcoes=(
        "Criar diretório"
        "Listar arquivos e diretórios"
        "Criar arquivo"
        "Contar arquivos de um diretório"
        "Relatório do diretório"
        "Sair"
    )

    PS3=$'\nSelecione uma opção (1-6): '

    while [[ "$continuar" == true ]]; do
        clear
        echo "======================================================="
        echo "       GERENCIADOR DE ARQUIVOS - SERVIDOR LINUX        "
        echo "======================================================="

        executou_acao=false

        select opcao in "${opcoes[@]}"; do
            executou_acao=true
            case "$REPLY" in
                1)
                    criar_diretorio
                    break
                    ;;
                2)
                    listar_conteudo
                    break
                    ;;
                3)
                    criar_arquivo
                    break
                    ;;
                4)
                    contar_arquivos
                    break
                    ;;
                5)
                    relatorio_diretorio
                    break
                    ;;
                6)
                    continuar=false
                    exibir_creditos
                    break
                    ;;
                *)
                    echo ""
                    echo "[ERRO] Opção inválida ('$REPLY'). Escolha um número entre 1 e 6."
                    pausar
                    break
                    ;;
            esac
        done

        # Proteção contra encerramento abrupto via Ctrl+D (EOF)
        if [[ "$executou_acao" == false ]]; then
            continuar=false
            exibir_creditos
        fi
    done
}

# ==============================================================================
# Ponto de Entrada do Script
# ==============================================================================
menu_principal