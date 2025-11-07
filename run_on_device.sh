#!/bin/bash
# Script pour lancer l'application sur un appareil physique

echo "🔍 Recherche des appareils connectés..."
flutter devices

echo ""
echo "📱 Pour tester le GPS en temps réel, connectez votre téléphone via USB"
echo ""
echo "Ensuite, lancez :"
echo "  flutter run"
echo ""
echo "L'application détectera automatiquement votre appareil et utilisera le GPS réel !"
