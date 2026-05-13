# 🐍 Cobrinha das Sílabas

**Cobrinha das Sílabas** é um jogo educativo desenvolvido em **Godot 4.6** que combina a mecânica clássica do jogo da cobrinha com exercícios de consciência fonológica e silábica, projetado especialmente para apoiar a alfabetização de crianças — incluindo crianças com necessidades especiais de aprendizagem.

---

## 🎮 Como Funciona

O jogador controla uma cobrinha em um cenário de grade. A cada rodada, uma **palavra** é apresentada com uma imagem ilustrativa, e esferas com sílabas aparecem espalhadas pelo campo. O objetivo é guiar a cobra até a **sílaba correta** que completa a palavra, evitando as sílabas erradas.

### Fluxo do Jogo

```
Intro (Vídeo) → Menu Principal → Jogo (Principal) → Game Over
                  ↑                    ↓
                  ←←←←← Voltar ←←←←←←←
```

1. **Intro** — Vídeo de apresentação da marca (pode ser pulado).
2. **Menu Principal** — Seleção de dificuldade (Fácil / Médio / Difícil) e botão para jogar.
3. **Jogo** — Gameplay da cobrinha com sílabas, pontuação, vidas e feedback visual.
4. **Game Over** — Estatísticas finais com opções de recomeçar ou voltar ao menu.

---

## 🏆 Níveis de Dificuldade

| Característica              | 🟢 Fácil        | 🟡 Médio         | 🔴 Difícil       |
|-----------------------------|------------------|-------------------|-------------------|
| **Velocidade**              | Lenta (0.5s)     | Moderada (0.4s)   | Rápida (0.3s)     |
| **Vidas**                   | 5                | 4                 | 3                 |
| **Sílabas na grade**        | 3                | 4                 | 4                 |
| **Atravessa paredes**       | ✅ Sim           | ✅ Sim            | ❌ Não            |
| **Auto-colisão**            | ❌ Não           | ✅ Sim            | ✅ Sim            |
| **Mecânica**                | Primeira sílaba  | Primeira sílaba   | Todas em sequência|
| **Palavras**                | 2 sílabas        | 2–3 sílabas       | 2–3 sílabas       |

---

## 📁 Estrutura do Projeto

```
cobrinha-das-silabas/
│
├── project.godot              # Configuração do projeto Godot 4.6
│
├── global.gd                  # Autoload: estado global, bancos de palavras, configurações
│
├── intro.gd / intro.tscn      # Tela de introdução (vídeo da marca)
├── menu_principal.gd / .tscn  # Menu principal com seleção de dificuldade
├── principal.gd / .tscn       # Cena principal do jogo (gameplay)
│
├── hud_acessibilidade.gd/.tscn# HUD lateral de acessibilidade (mute, volume, sair)
│
├── IntroNinoEdu.ogv           # Vídeo de introdução
├── icon.svg                   # Ícone do projeto
│
├── audio/                     # Efeitos sonoros e músicas
│   ├── acerto.wav             # Som ao acertar a sílaba
│   ├── erro.wav               # Som ao errar a sílaba
│   ├── botao.wav              # Som de clique nos botões
│   ├── game-over.wav          # Som de fim de jogo
│   ├── fundo1.ogg             # Música de fundo (opção 1)
│   ├── fundo2.ogg             # Música de fundo (opção 2)
│   └── fundo3.ogg             # Música de fundo (opção 3)
│
├── imagens/                   # Assets visuais
│   ├── bg_floresta.png        # Background do menu (tema floresta)
│   ├── cobra_mascote.png      # Cobra mascote (menu)
│   ├── cobra_mascote_corrigindo.png  # Cobra na tela de correção
│   ├── cobra_mascote_triste.png      # Cobra na tela de game over
│   ├── gato.png, bala.png, ...       # Ilustrações das palavras
│   └── (28 imagens de palavras)
│
├── .gitignore                 # Arquivos ignorados pelo Git
├── .gitattributes             # Normalização de EOL
├── .editorconfig              # Configuração do editor
└── README.md                  # Este arquivo
```

---

## 🔍 Descrição dos Principais Arquivos

### `global.gd` — Autoload Global

Script carregado automaticamente que gerencia todo o estado compartilhado:

- **Bancos de palavras** — Três conjuntos de palavras organizados por dificuldade (Fácil: 15 palavras, Médio: 13, Difícil: 13). Cada entrada contém a palavra, suas sílabas corretas, sílabas erradas (distratores) e o caminho para a imagem ilustrativa.
- **Configurações de dificuldade** — Velocidade do timer, número de vidas, quantidade de sílabas na grade, permissão para atravessar paredes e auto-colisão.
- **Anti-repetição** — Histórico das últimas 3 palavras sorteadas para evitar repetições consecutivas.
- **Áudio** — Seleção aleatória de música de fundo entre 3 opções, controle de volume e mute.
- **Estatísticas** — Contagem de acertos e erros durante a partida.

### `principal.gd` — Lógica do Jogo

O coração do jogo, responsável por:

- **Movimentação da cobra** — Controle por setas do teclado com interpolação suave (smoothstep) para animação fluida.
- **Detecção de colisão** — Verificação contra paredes (Difícil), corpo próprio (Médio/Difícil) e esferas de sílabas.
- **Sistema de acerto/erro** — Ao acertar, a cobra cresce e confetes explodem na tela. Ao errar, a cobra encolhe 2 segmentos e uma tela de correção mostra a resposta certa.
- **Renderização custom** — Toda a grade, cobra (com olhos, pupilas e língua animada), esferas com brilho e confetes são desenhados programaticamente via `_draw()`.
- **Sistema de pausa** — Botão de pause no topo da tela e atalho por tecla Escape, com overlay mostrando estatísticas e opções de retomar ou ir ao menu.

### `menu_principal.gd` — Menu Interativo

Menu com animações de entrada (fade-in, slide-in), esferas decorativas flutuantes, botão de jogar com efeito de pulsação e seleção visual dos três níveis de dificuldade com feedback de borda e escala.

### `hud_acessibilidade.gd` — Controles de Acessibilidade

HUD lateral presente durante o jogo com:
- Botão de **sair** (volta ao menu)
- Botão de **mute/unmute** com ícones visuais
- **Slider de volume** vertical

### `intro.gd` — Tela de Introdução

Reproduz o vídeo institucional `IntroNinoEdu.ogv` e permite pular com clique no botão ou qualquer tecla do teclado.

---

## 🎨 Recursos Visuais e Sonoros

- **Cobra desenhada programaticamente** — Cabeça com olhos, pupilas que seguem a direção, língua bifurcada com animação, corpo com gradiente e segmentos sombreados.
- **Esferas de sílabas** — Com efeito de flutuação, pulsação, sombra e brilho especular.
- **Confetes** — Sistema de partículas ao acertar com 80 partículas coloridas, rotação e ondulação.
- **3 músicas de fundo** — Sorteadas aleatoriamente a cada partida (em loop).
- **Efeitos sonoros** — Sons distintos para acerto, erro, game over e cliques.

---

## 🧠 Contribuição Educacional

### Para Quem Foi Projetado

O **Cobrinha das Sílabas** foi desenvolvido com foco em crianças em fase de alfabetização, com atenção especial a **crianças com necessidades especiais de aprendizagem**, como dificuldades de leitura, dislexia e outros transtornos de aprendizagem.

### Fundamentação Pedagógica

O jogo trabalha competências essenciais da alfabetização:

1. **Consciência Fonológica e Silábica** — O jogador precisa identificar e discriminar sílabas, desenvolvendo a habilidade de segmentar e recombinar unidades sonoras das palavras. Esta é uma das habilidades mais preditivas do sucesso na leitura.

2. **Associação Imagem-Palavra** — Cada palavra é acompanhada de uma ilustração, reforçando a conexão entre significante (som/escrita) e significado (conceito visual), fortalecendo o vocabulário e a compreensão.

3. **Progressão Gradual de Complexidade** — Os três níveis de dificuldade permitem que o aprendizado aconteça de forma scaffolded (com andaimes):
   - **Fácil**: Palavras curtas (2 sílabas) com apenas a primeira sílaba oculta — ideal para crianças iniciantes.
   - **Médio**: Palavras mais longas com mais distratores e desafios motores adicionais.
   - **Difícil**: Exige completar todas as sílabas em sequência, trabalhando a consciência da estrutura completa da palavra.

4. **Feedback Imediato e Construtivo** — A tela de correção não apenas informa o erro, mas mostra a resposta correta, transformando cada erro em oportunidade de aprendizagem. O mascote da cobra aparece com expressão encorajadora, reforçando que errar faz parte do processo.

5. **Engajamento Multissensorial** — A combinação de estímulos visuais (cores vibrantes, animações, confetes), auditivos (músicas, efeitos sonoros) e motores (controle da cobra) atende a diferentes estilos de aprendizagem e mantém o engajamento, especialmente importante para crianças com déficit de atenção.

6. **Reforço Positivo** — Confetes e efeitos visuais comemoram cada acerto, e a cobra cresce como recompensa visual tangível, estimulando a motivação intrínseca.

7. **Acessibilidade** — Controles de volume/mute e interface simplificada atendem a necessidades sensoriais diversas. O sistema de pausa permite intervalos quando necessário.

### Alinhamento com a BNCC

O jogo está alinhado com as seguintes competências da Base Nacional Comum Curricular (BNCC) para o Ensino Fundamental — Anos Iniciais:

- **(EF01LP05)** — Reconhecer o sistema de escrita alfabética como representação dos sons da fala.
- **(EF01LP06)** — Segmentar oralmente palavras em sílabas.
- **(EF01LP07)** — Identificar fonemas e sua representação por letras.
- **(EF02LP01)** — Utilizar, ao produzir o texto, grafia correta de palavras conhecidas ou com estruturas silábicas já dominadas.

---

## 🚀 Como Executar

### Pré-requisitos

- [Godot Engine 4.6+](https://godotengine.org/download/) (versão Standard ou .NET)

### Passos

1. Clone este repositório:
   ```bash
   git clone https://github.com/seu-usuario/cobrinha-das-silabas.git
   ```
2. Abra o **Godot Engine 4.6+**.
3. Clique em **"Importar"** e selecione o arquivo `project.godot` na pasta do projeto.
4. Pressione **F5** (ou clique em ▶) para executar o jogo.

---

## 🛠 Tecnologias

| Tecnologia       | Uso                                          |
|------------------|----------------------------------------------|
| Godot 4.6        | Engine de jogo (GDScript, cenas, renderização)|
| GDScript         | Linguagem de programação do jogo             |
| Forward+         | Pipeline de renderização                     |
| OGG Vorbis       | Formato das músicas de fundo                 |
| WAV              | Formato dos efeitos sonoros                   |
| OGV (Theora)     | Formato do vídeo de introdução               |

---

## 📜 Licença

Este projeto foi desenvolvido com fins educacionais.

---

<p align="center">
  Desenvolvido com 💚 para a educação inclusiva brasileira
</p>
