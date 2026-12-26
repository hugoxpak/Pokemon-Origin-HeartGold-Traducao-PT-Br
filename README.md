# Pokémon Origin HeartGold Version — Tradução PT-BR

Tradução completa para **Português Brasileiro (PT-BR)** da ROM hack **Pokémon Origin HeartGold Version** *[base EN v4.0.3 / v1.0.0-rc8](https://originheartgold.github.io/)* para Nintendo DS.

![Status](https://img.shields.io/badge/Progresso-100%25%20Traduzido-brightgreen)
![Revisão](https://img.shields.io/badge/Revis%C3%A3o-35%25%20(In--Game)-yellow)
![Versão](https://img.shields.io/badge/Vers%C3%A3o-v1.5.3-blue)
![Plataforma](https://img.shields.io/badge/Plataforma-Nintendo%20DS-red)

---

## 📋 O que está traduzido (`v1.5.3`)

* **Textos Principais (`817 / 817` arquivos de `a/0/2/7` — `textos_ptbr/`):**
  História completa, diálogos de NPCs, Pokégear, menus, PC de armazenamento, opções `Sim`/`Não` (incluindo PC e telas de confirmação), verificador/editor de EVs, itens, descrições de golpes e *Abilities*, Battle Frontier e Pokédex (`73.988` strings validadas).
* **Sistema de Batalha (`4 / 4` arquivos de `battle/string/battle_string.narc` — `textos_batalha_ptbr/`):**
  Menus de combate (`LUTAR`, `MOCHILA`, `POKéMON`, `FUGIR`, `INFO`), climas, terrenos, condições de batalha, captura, eficácia de tipos e mensagens em combate (`2.881` strings validadas).
* **Configurações Avançadas (`arm9.bin`):**
  Segunda página de opções (`DIFICULD.`) totalmente traduzida, incluindo seleção de dificuldade, rótulo **`TUDO`** para itens em batalha e suas respectivas descrições.
* **Correções Técnicas, Bugs da ROM Hack, Fontes e Polimento:**
  * **Novidades e correções da `v1.5.3`:**
    * **Revisão geral de quebras de linha e textos cortados (`15` arquivos de `a/0/2/7` + `battle_string/0003.txt`):** descrições de golpes (`0738.txt`) ajustadas por largura real de pixels (`<= 120 px` / `<= 5` linhas na `Font[0]`, eliminando cortes no Resumo do Pokémon); descrições de itens (`0218.txt`), *Abilities* (`0712.txt`), Pokédex e categorias (`0792`, `0793`, `0798`, `0803`, `0809`), decorações (`0726`), selos (`0427`), UI da *Chain Catch* (`0814`), botões de ginásios de Sinnoh (`0206`) e rótulos curtos (`0023`, `0227`, `battle/0003`);
    * **Elevadores (`0531.txt`, `0493.txt` e `a/0/1/2[793]`):** botões da **Silph Co.** ajustados sem cortes (`1F Saguão`..`7F Saguão / do Presidente` e `s/parada`) e botões do elevador da **Celadon Department Store** atualizados com descrições de 2 linhas para cada andar (`1ºA: Terra / Recepção`, `2ºA: Mercado / do Treinador`, `3ºA: Loja / de TMs`, `4ºA: Wiseman / Presentes`, `5ºA: Perfumes / Ervas/Berries`, `6ºA: / Cobertura`);
    * **Correção gráfica 3D da Pokémon Tower em Lavender (`a/0/6/5`):** corrigido o *z-fighting* nos tapetes e escadas dos mapas `681` e `682` (`d_mat01`, `stair_u01`, `stair_d02` elevados para `Y = 0.10`), eliminando recortes visuais ao caminhar na neblina;
    * **Melhoria na Light Ball (`OV9[14]` + `0218.txt`):** efeito ampliado de exclusivo do Pikachu para **qualquer Pokémon do tipo Elétrico** (`2×` Ataque e Atq. Esp.), com descrição atualizada no jogo.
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
