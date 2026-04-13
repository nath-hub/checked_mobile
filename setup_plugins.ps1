# Script pour réparer et initialiser les plugins
Write-Host "🔧 Nettoyage complet..." -ForegroundColor Yellow
flutter clean

Write-Host "📦 Téléchargement des dépendances..." -ForegroundColor Yellow
flutter pub get

Write-Host "🔑 Mise à jour des dépendances..." -ForegroundColor Yellow
flutter pub upgrade

Write-Host "✅ Configuration terminée!" -ForegroundColor Green
Write-Host "Prochaines étapes:" -ForegroundColor Cyan
Write-Host "1. Raccordez un appareil Android ou démarrez un émulateur" -ForegroundColor White
Write-Host "2. Exécutez: flutter run" -ForegroundColor White
