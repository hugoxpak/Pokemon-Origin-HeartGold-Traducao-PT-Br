# Pokémon Origin HeartGold Version — Tradução PT-BR

Tradução completa para **Português Brasileiro (PT-BR)** da ROM hack **Pokémon Origin HeartGold Version (EN v4.0.3 / v1.0.0-rc8)** para Nintendo DS.

## O que está traduzido (v1.4.4)
- **817 / 817 arquivos** de `a/0/2/7` (`textos_ptbr/`): história, diálogos de NPCs, Pokégear, menus, itens, descrições de golpes e Abilities, Battle Frontier e Pokédex.
- **4 / 4 arquivos** de `battle/string/battle_string.narc` (`textos_batalha_ptbr/`): menus de batalha (`LUTAR`, `MOCHILA`, `POKéMON`, `FUGIR`, `INFO`), climas, terrenos, captura, eficácia e mensagens em combate.
- **Segunda página de Configurações (`DIFICULD.`):** opções de dificuldade e descrições no `arm9.bin`.
- **Correções de nomes e interface:**
  - Descompressão e restauração dos nomes de Treinadores em `0719.txt` (corrigindo caracteres corrompidos).
  - Ajuste de quebra de linha (`<= 38` caracteres nos balões de diálogo e `<= 22` caracteres no resumo do Pokémon).
  - Correção dos glifos `Ã`, `Õ`, `õ` e acentos nas fontes de botões/interface (`a/0/1/6`).

## Como aplicar a tradução (jogadores)
Este repositório **não** distribui ROMs `.nds`. Para jogar em português:

1. Baixe o patch **`.xdelta`** mais recente na aba **Releases** deste repositório.
2. Tenha a ROM base **`Pokemon Origin HeartGold Version (EN).nds`** (v4.0.3 EN v1.0.0-rc8).
3. Abra o **Delta Patcher** (ou outro aplicador de patches `.xdelta`):
   - **Original file:** selecione `Pokemon Origin HeartGold Version (EN).nds`
   - **XDelta patch:** selecione o arquivo `.xdelta` baixado
   - Clique em **Apply patch**.
4. Abra a ROM gerada no seu emulador (recomendado: **melonDS**) ou console.

## Estrutura do repositório
- `textos_ptbr/` — Arquivos de texto principais (`a/0/2/7`, `0000.txt` a `0816.txt`)
- `textos_batalha_ptbr/` — Textos do sistema de batalha (`battle/string/battle_string.narc`, `0000.txt` a `0003.txt`)
- `tools/` — Scripts PowerShell usados para extração, validação de round-trip/tags e empacotamento
- `INDICE_TEXTOS.md` — Índice de referência dos 817 arquivos de texto
