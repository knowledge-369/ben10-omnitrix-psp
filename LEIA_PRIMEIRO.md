# Ben 10 — Omnitrix Arena Android (primeira versao jogavel)

O jogo foi reconstruido para o **Godot 4.7.2** a partir dos GLBs do projeto
PSP, e nao e uma ISO renomeada. Este pacote contem o **codigo-fonte Godot**,
nao um APK pronto. Na versao inicial, os modelos e varias acoes originais
estao presentes, mas a jogabilidade e os poderes ainda sao simplificados.

## O que ja funciona

- Cinco formas selecionaveis: Ben, Quatro Bracos, Diamante, Fantasmatico e XLR8.
- Os clipes de Quatro Bracos originais (sem modificar o modelo anterior).
- O XLR8 com cinco animacoes criadas no Blender.
- Arena 3D, camera seguindo por tras, colisao e movimento analogico.
- HUD Omnitrix circular (sem quadrado) e botoes na tela do Android.
- Socos, salto, 10 inimigos por onda, 3 ondas, 150 de HP para cada inimigo.
- Golpe de impacto, cristais do chao, paralisia do Fantasmatico e dash do XLR8.
- Recuperacao da vida ao transformar e opcao transformacao infinita no menu.

## Limitacoes conhecidas desta primeira versao

- Diamante e Fantasmatico vieram SEM esqueleto; os modelos permanecem rigidos
  e usam movimentacao basica do corpo. Nao sao animacoes finais.
- Os inimigos sao malhas 3D provisórias, e nao o DNAlien texturizado do PSP.
- Efeitos avancados e a transformacao de raio X ainda nao foram portados.
- A animacao da possessao do Fantasmatico nao e uma mecanica completa.
- O modelo do XLR8 tem imagens de textura grandes: o APK pode ficar pesado.
- FPS deve ser medido no dispositivo; 60 FPS NAO foram confirmados no Android.

## Jogar no Linux

1. Instale Godot 4.7.2 Standard (nao .NET).
2. Abra `project.godot` no Godot e selecione renderizacao `Compatibility`.
3. Espere importar os arquivos GLB (pode demorar no notebook de 4 GB).
4. Pressione **F6** ou **F5** para executar a cena.

Controles no notebook: WASD = andar, J = soco, K = especial, Q = escolher alien,
E = transformar, Espaco = pular, Esc = abrir menu.
No celular: joystick e botoes desenhados na tela.

## Gerar APK no proprio notebook

Siga a documentacao oficial do Godot:
https://docs.godotengine.org/pt-br/4.x/tutorials/export/exporting_for_android.html

Voce precisara do **Android SDK**, **OpenJDK 17** e dos **templates Android
de exportacao do Godot 4.7.2**. No Godot, abra Projeto > Exportar > Android,
configure os caminhos do SDK e exporte o APK de depuracao.

Se tudo estiver configurado, o terminal pode executar:

```bash
bash compilar_android_linux.sh
```

## Gerar APK pelo GitHub (melhor para notebook de 4 GB)

O projeto inclui `.github/workflows/gerar_apk_android.yml`, que usa um
computador do GitHub Actions. Depois que TODOS os arquivos do projeto
estiverem na raiz de um repositorio GitHub:

1. Abra a aba **Actions** do repositorio.
2. Escolha **Gerar APK Android (Godot)**.
3. Toque em **Run workflow** e aguarde a conclusao.
4. Em **Artifacts**, baixe `Ben10_Omnitrix_Arena_Android_APK`.
5. Extraia o APK do artifact e instale no seu Android.

**IMPORTANTE**: o fluxo GitHub foi preparado mas nao executado neste ambiente,
por falta de SDK e templates Android locais. Caso falhe, envie o log da etapa
que falhou para corrigirmos.

## Direitos de terceiros

Este projeto e um prototipo de fã para uso pessoal. Ben 10 e seus personagens
pertencem aos respectivos titulares; consulte licencas dos GLBs antes de
publicar ou distribuir o jogo.
