@echo off
REM Apaga os ficheiros da versao antiga que ja nao sao usados.
cd /d "%~dp0"
del /q lib\app.dart 2>nul
rmdir /s /q lib\config 2>nul
rmdir /s /q lib\l10n 2>nul
rmdir /s /q lib\repositories 2>nul
rmdir /s /q lib\state 2>nul
rmdir /s /q lib\utils 2>nul
del /q lib\services\demo_news_service.dart 2>nul
del /q lib\services\news_exception.dart 2>nul
del /q lib\widgets\app_logo.dart 2>nul
del /q lib\widgets\article_card.dart 2>nul
del /q lib\widgets\featured_carousel.dart 2>nul
del /q lib\widgets\language_filter_button.dart 2>nul
del /q lib\widgets\news_image.dart 2>nul
del /q lib\widgets\state_views.dart 2>nul
echo Ficheiros antigos apagados.
pause
