@echo off
chcp 65001 >nul
title Subir o projeto para o GitHub
setlocal

echo.
echo  ===================================================
echo    Subir o projeto Studio para o GitHub
echo  ===================================================
echo.

cd /d "%~dp0"

if not exist "package.json" goto :pasta_errada

where git >nul 2>&1
if errorlevel 1 goto :sem_git

for /f "delims=" %%i in ('git config user.email 2^>nul') do set "GITEMAIL=%%i"
if not defined GITEMAIL goto :pedir_email
goto :tem_email

:pedir_email
echo  O Git ainda nao sabe quem voce e. Isso e perguntado uma unica vez.
echo.
set /p "GITEMAIL=  Seu e-mail do GitHub: "
if not defined GITEMAIL goto :cancelado
set /p "GITNOME=  Seu nome: "
if not defined GITNOME set "GITNOME=Bruno"
git config --global user.email "%GITEMAIL%"
git config --global user.name "%GITNOME%"
echo.

:tem_email
echo  Crie um repositorio VAZIO no GitHub (sem README, sem .gitignore)
echo  e copie o endereco dele.
echo.
echo  Exemplo: https://github.com/seu-usuario/studio-nails.git
echo.
set /p "REPO=  Cole o endereco aqui e tecle Enter: "
if not defined REPO goto :cancelado

echo.
echo  --- Preparando os arquivos ---
if not exist ".git" (
    git init
    git branch -M main
)

git add .
git commit -m "Sistema de gestao para estudio de beleza" 2>nul
if errorlevel 1 echo  (nenhuma alteracao nova para enviar)

git remote remove origin >nul 2>&1
git remote add origin "%REPO%"

echo.
echo  --- Enviando ---
echo  Pode abrir uma janela do navegador pedindo autorizacao do GitHub.
echo  Autorize e volte para esta tela.
echo.
git push -u origin main
if errorlevel 1 goto :falhou

echo.
echo  ===================================================
echo    PRONTO. O projeto esta no GitHub.
echo  ===================================================
echo.
echo  Da proxima vez que mudar algo, e so rodar este
echo  arquivo de novo: ele reenvia so o que mudou.
echo.
pause
exit /b 0

:pasta_errada
echo  [X] Este arquivo precisa ficar DENTRO da pasta studio-nails,
echo      do lado do package.json. Mova e rode de novo.
echo.
pause
exit /b 1

:sem_git
echo  [X] O Git nao esta instalado neste computador.
echo.
echo      1. Baixe em: https://git-scm.com/download/win
echo      2. Instale clicando em "Next" ate o fim (opcoes padrao)
echo      3. Feche esta janela e rode este arquivo de novo
echo.
pause
exit /b 1

:falhou
echo.
echo  [X] O envio falhou. Causas mais comuns:
echo      - o repositorio nao esta vazio (tem README ou .gitignore)
echo      - o endereco foi colado errado
echo      - a autorizacao no navegador nao foi concluida
echo.
echo  Me mande o texto que apareceu acima que eu te digo o que e.
echo.
pause
exit /b 1

:cancelado
echo.
echo  Cancelado. Nada foi enviado.
echo.
pause
exit /b 1
