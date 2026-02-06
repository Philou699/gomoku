#!/bin/bash

# Script de test basique pour Gomoku AI
# Couleurs pour l'affichage
GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

AI_BINARY="./pbrain-gomoku-ai"

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}   GOMOKU AI - TESTS BASIQUES${NC}"
echo -e "${BLUE}========================================${NC}\n"

# Vérification de l'existence du binaire
if [ ! -f "$AI_BINARY" ]; then
    echo -e "${RED}❌ Erreur: Le binaire $AI_BINARY n'existe pas${NC}"
    echo -e "   Exécutez 'make' pour compiler le projet"
    exit 1
fi

echo -e "${GREEN}✓ Binaire trouvé${NC}\n"

# Test 1: Commande START
echo -e "${BLUE}Test 1: Commande START${NC}"
echo "START 20" | timeout 2s $AI_BINARY > /tmp/gomoku_test.txt 2>&1
RESULT=$(cat /tmp/gomoku_test.txt)
if [ "$RESULT" = "OK" ]; then
    echo -e "${GREEN}✓ START 20 → OK${NC}"
else
    echo -e "${RED}✗ START 20 → $RESULT (attendu: OK)${NC}"
fi
echo ""

# Test 2: Commande ABOUT
echo -e "${BLUE}Test 2: Commande ABOUT${NC}"
echo "ABOUT" | timeout 2s $AI_BINARY > /tmp/gomoku_test.txt 2>&1
RESULT=$(cat /tmp/gomoku_test.txt)
echo -e "Réponse: ${GREEN}$RESULT${NC}"
echo ""

# Test 3: START + BEGIN (premier coup)
echo -e "${BLUE}Test 3: START + BEGIN (premier coup)${NC}"
(echo "START 20"; echo "BEGIN") | timeout 2s $AI_BINARY > /tmp/gomoku_test.txt 2>&1
RESULT=$(cat /tmp/gomoku_test.txt)
echo -e "Réponse:\n${GREEN}$RESULT${NC}"
echo ""

# Test 4: START + TURN (réponse à un coup adversaire)
echo -e "${BLUE}Test 4: START + TURN 10,10${NC}"
(echo "START 20"; echo "TURN 10,10") | timeout 2s $AI_BINARY > /tmp/gomoku_test.txt 2>&1
RESULT=$(cat /tmp/gomoku_test.txt)
echo -e "Réponse:\n${GREEN}$RESULT${NC}"
echo ""

# Test 5: Séquence complète de coups
echo -e "${BLUE}Test 5: Séquence de plusieurs coups${NC}"
(echo "START 20"; echo "BEGIN"; sleep 0.1; echo "TURN 9,9"; sleep 0.1; echo "TURN 11,11") | timeout 5s $AI_BINARY > /tmp/gomoku_test.txt 2>&1
RESULT=$(cat /tmp/gomoku_test.txt)
echo -e "Réponse:\n${GREEN}$RESULT${NC}"
echo ""

# Test 6: Commande RESTART
echo -e "${BLUE}Test 6: RESTART${NC}"
(echo "START 20"; echo "BEGIN"; echo "RESTART") | timeout 2s $AI_BINARY > /tmp/gomoku_test.txt 2>&1
RESULT=$(cat /tmp/gomoku_test.txt)
echo -e "Réponse:\n${GREEN}$RESULT${NC}"
echo ""

# Test 7: Test de situation gagnante
echo -e "${BLUE}Test 7: Situation gagnante (4 pierres alignées)${NC}"
cat << 'EOF' | timeout 3s $AI_BINARY > /tmp/gomoku_test.txt 2>&1
START 20
BOARD
10,10,1
11,10,1
12,10,1
13,10,1
DONE
EOF
RESULT=$(cat /tmp/gomoku_test.txt)
echo -e "Réponse:\n${GREEN}$RESULT${NC}"
EXPECTED_MOVE=$(echo "$RESULT" | grep -E "^(9,10|14,10)")
if [ ! -z "$EXPECTED_MOVE" ]; then
    echo -e "${GREEN}✓ L'IA joue un coup gagnant: $EXPECTED_MOVE${NC}"
else
    echo -e "${RED}✗ L'IA n'a pas joué le coup gagnant (attendu: 9,10 ou 14,10)${NC}"
fi
echo ""

# Test 8: Test de défense (bloquer 4 pierres adverses)
echo -e "${BLUE}Test 8: Défense (bloquer 4 pierres adverses)${NC}"
cat << 'EOF' | timeout 3s $AI_BINARY > /tmp/gomoku_test.txt 2>&1
START 20
BOARD
10,10,2
11,10,2
12,10,2
13,10,2
DONE
EOF
RESULT=$(cat /tmp/gomoku_test.txt)
echo -e "Réponse:\n${GREEN}$RESULT${NC}"
DEFENSIVE_MOVE=$(echo "$RESULT" | grep -E "^(9,10|14,10)")
if [ ! -z "$DEFENSIVE_MOVE" ]; then
    echo -e "${GREEN}✓ L'IA bloque correctement: $DEFENSIVE_MOVE${NC}"
else
    echo -e "${RED}✗ L'IA n'a pas bloqué (attendu: 9,10 ou 14,10)${NC}"
fi
echo ""

# Nettoyage
rm -f /tmp/gomoku_test.txt

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}   Tests terminés !${NC}"
echo -e "${BLUE}========================================${NC}"
