# Pokémon Origin HeartGold Version — Tradução PT-BR

Tradução completa para **Português Brasileiro (PT-BR)** da ROM hack **Pokémon Origin HeartGold Version** *[base EN v4.0.3 / v1.0.0-rc8](https://originheartgold.github.io/)* para Nintendo DS.

![Status](https://img.shields.io/badge/Progresso-100%25%20Traduzido-brightgreen)
![Revisão](https://img.shields.io/badge/Revis%C3%A3o-30%25%20(In--Game)-yellow)
![Versão](https://img.shields.io/badge/Vers%C3%A3o-v1.4.9-blue)
![Plataforma](https://img.shields.io/badge/Plataforma-Nintendo%20DS-red)

---

## 📋 O que está traduzido (`v1.4.9`)

* **Textos Principais (`817 / 817` arquivos de `a/0/2/7` — `textos_ptbr/`):**
  História completa, diálogos de NPCs, Pokégear, menus, PC de armazenamento, opções `Sim`/`Não` (incluindo PC e telas de confirmação), verificador/editor de EVs, itens, descrições de golpes e *Abilities*, Battle Frontier e Pokédex (`73.981` strings validadas).
* **Sistema de Batalha (`4 / 4` arquivos de `battle/string/battle_string.narc` — `textos_batalha_ptbr/`):**
  Menus de combate (`LUTAR`, `MOCHILA`, `POKéMON`, `FUGIR`, `INFO`), climas, terrenos, condições de batalha, captura, eficácia de tipos e mensagens em combate (`2.881` strings validadas).
* **Configurações Avançadas (`arm9.bin`):**
  Segunda página de opções (`DIFICULD.`) totalmente traduzida, incluindo seleção de dificuldade, rótulo **`TUDO`** para itens em batalha e suas respectivas descrições.
* **Correções Técnicas, Bugs da ROM Hack, Fontes e Polimento:**
  * **Correções da `v1.4.9`:**
    * **Itens da Mochila em batalhas selvagens (`arm9.bin`):** corrigido o bug herdado da ROM hack original em que, mesmo com itens liberados nas Configurações (`ITENS BATALHA = TUDO`), apenas parte dos itens aparecia contra Pokémon selvagens (ocultando poções avançadas, *Revive* e curas de status, além de gerar `None / ???` em *Último item usado*). Agora todos os itens funcionam normalmente contra treinadores e Pokémon selvagens (incluindo batalhas selvagens em dupla), preservando a opção de restrição de itens nas Configurações;
    * **Classes de Treinadores (`0720.txt`):** encurtadas as 13 classes que excediam o limite de 16 caracteres do *buffer* (`máx. 16/16`), prevenindo cortes em batalha.
  * **Ajustes de textos cortados *in-game* (`v1.4.8`):**
    * Contador de turnos na tela `INFO` de batalha ajustado para `X tur.` (evitando corte do número);
    * Botões do NPC das Insígnias de Kanto em Pewter City padronizados para `Gym <Cidade>` e `Outras` (evitando corte nos nomes das cidades);
    * Rótulo inferior do verificador/editor de EVs ajustado para `EVs restantes`.
  * **Nomes de Treinadores e Bosses em batalha (`0719.txt`):** aplicada compressão nativa de 9 bits (`0xF100`) aos 59 nomes com 8–10 caracteres (como *Gyarados* da Rota 3, *Articuno*, *Giovanni*, *Lt. Surge*, *Prof. Oak*, *Dragonite*, etc.), eliminando caracteres japoneses/chineses corrompidos durante as batalhas.
  * **Molduras de diálogo em batalha (`OV9[14]` e `a/0/3/8`):** corrigido o bug da ROM hack original que carregava os *tiles* fixos da moldura padrão misturados com a paleta da moldura selecionada nas Opções (causando layout incorreto e faixas magenta/ciano em 13 das 20 janelas). Agora todas as **20 molduras (`Janela Tipo 1` a `20`)** aparecem exatamente iguais ao modelo das Opções também nas batalhas.
  * **Quebra de linha padronizada sem cortes na tela:**
    * `<= 38` caracteres por linha nos diálogos do mapa;
    * `<= 30` caracteres por linha nos diálogos e condições de batalha (`INFO` e caixa de batalha com rolagem nativa);
    * `<= 22` caracteres por linha no resumo, atributos, características e preferências de sabor do Pokémon.
  * **Fontes e glifos completos (`a/0/1/6`):** restauração e correção de `Ã`, `Õ`, `õ`, `×`, `{PK}`, `{MN}`, `Ä`, `Ü`, `ï`, `ü`, `°` e acentuação completa nas fontes de botões, menus e interface.
  * **Banner da ROM em Português:** título exibido no menu do console / **TWiLight Menu++** alterado do nome original em japonês para **`Pokémon Origin HeartGold (PT-BR)`**.
  * **Integridade e pacote de Cheats revisado (`27` códigos compatíveis):** ROM verificada sem sobreposições de FAT, CRCs válidos e cabeçalho estável (`IPKJ` / CRC32 `DFEE2320` no R4CCE) acompanhada de lista de cheats revisados e corrigidos contra *crashes* para `usrcheat.dat` (60 FPS global/batalha, Widescreen, velocidade de movimento, dinheiro/fichas, Day Care/ovos, clonagem, Shiny Hatch, Max IVs, captura, entre outros).

---

## 🎮 Como aplicar a tradução (Jogadores)

> **Aviso Legal:** Este repositório **não** hospeda nem distribui ROMs `.nds` protegidas por direitos autorais. Você deve fornecer sua própria cópia legal do jogo base.

### 1. Requisitos
* O patch **`.xdelta`** mais recente disponível na aba **[Releases](../../releases)** deste repositório.
* A ROM base limpa: **`Pokemon HeartGold Version (USA).nds`**.
* Um aplicador de patches `.xdelta`, como o **[Delta Patcher](https://github.com/marco-calautti/DeltaPatcher/releases)** (Windows/Linux/macOS) ou **[UniPatcher](https://play.google.com/store/apps/details?id=org.emunix.unipatcher)** (Android).

### 2. Passo a passo
1. Abra o **Delta Patcher**.
2. Em **Original file**, selecione o arquivo `Pokemon HeartGold Version (USA).nds`.
3. Em **XDelta patch**, selecione o arquivo `.xdelta` da tradução.
4. Clique em **Apply patch** e aguarde a confirmação.
5. Abra a ROM gerada no seu emulador ou console.

### 3. Plataformas e Configurações Recomendadas
* **PC / Android:** **melonDS** (modo DS padrão, limite de **30 FPS** para manter a velocidade original das animações).
* **Nintendo 3DS / DSi:** **TWiLight Menu++** (use as configurações individuais da ROM no **Padrão** / clock de 67 MHz).

---

## 📁 Estrutura do Repositório

| Pasta / Arquivo | Descrição |
| :--- | :--- |
| `tools/` | Scripts PowerShell utilizados para extração, validação de *round-trip*/tags e empacotamento. |
| `INDICE_TEXTOS.md` | Índice de referência mapeando os 817 arquivos de texto do jogo. |
