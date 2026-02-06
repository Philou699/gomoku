#!/bin/bash

# Script de test interactif pour Gomoku AI
AI_BINARY="./pbrain-gomoku-ai"

echo "========================================"
echo "   GOMOKU AI - TEST INTERACTIF"
echo "========================================"
echo ""
echo "Ce script vous permet de tester manuellement l'IA."
echo "Tapez vos commandes (START, BEGIN, TURN, BOARD, etc.)"
echo "Tapez 'quit' ou 'END' pour quitter."
echo ""
echo "Exemples de commandes:"
echo "  START 20"
echo "  BEGIN"
echo "  TURN 10,10"
echo "  ABOUT"
echo "  RESTART"
echo ""
echo "Commandes BOARD:"
echo "  BOARD"
echo "  10,10,1"
echo "  11,11,2"
echo "  DONE"
echo ""
echo "----------------------------------------"
echo ""

if [ ! -f "$AI_BINARY" ]; then
    echo "❌ Erreur: Le binaire $AI_BINARY n'existe pas"
    echo "   Exécutez 'make' pour compiler le projet"
    exit 1
fi

# Lance l'IA en mode interactif
exec $AI_BINARY
