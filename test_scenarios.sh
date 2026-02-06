#!/bin/bash

# Tests de scénarios avancés pour Gomoku AI
GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

AI_BINARY="./pbrain-gomoku-ai"

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}   GOMOKU AI - SCÉNARIOS AVANCÉS${NC}"
echo -e "${BLUE}========================================${NC}\n"

if [ ! -f "$AI_BINARY" ]; then
    echo -e "${RED}❌ Erreur: $AI_BINARY n'existe pas${NC}"
    exit 1
fi

# Fonction de test
run_scenario() {
    local test_name="$1"
    local expected="$2"
    shift 2
    
    echo -e "${YELLOW}>>> $test_name${NC}"
    
    # Exécute le test
    local result=$(timeout 5s $AI_BINARY <<< "$@" 2>&1 | tail -1)
    
    echo -e "    Coup joué: ${GREEN}$result${NC}"
    
    if echo "$result" | grep -qE "$expected"; then
        echo -e "    ${GREEN}✓ PASSÉ${NC} (attendu: $expected)"
        return 0
    else
        echo -e "    ${RED}✗ ÉCHOUÉ${NC} (attendu: $expected, obtenu: $result)"
        return 1
    fi
    echo ""
}

passed=0
total=0

# Scénario 1: Coup gagnant horizontal
total=$((total + 1))
echo -e "\n${BLUE}Scénario 1: Coup gagnant horizontal (●●●● _)${NC}"
run_scenario "4 pierres horizontales" "^(9,10|14,10)" "START 20
BOARD
10,10,1
11,10,1
12,10,1
13,10,1
DONE" && passed=$((passed + 1))

# Scénario 2: Coup gagnant vertical
total=$((total + 1))
echo -e "\n${BLUE}Scénario 2: Coup gagnant vertical${NC}"
run_scenario "4 pierres verticales" "^(10,9|10,14)" "START 20
BOARD
10,10,1
10,11,1
10,12,1
10,13,1
DONE" && passed=$((passed + 1))

# Scénario 3: Coup gagnant diagonal
total=$((total + 1))
echo -e "\n${BLUE}Scénario 3: Coup gagnant diagonal${NC}"
run_scenario "4 pierres diagonales" "^(9,9|14,14)" "START 20
BOARD
10,10,1
11,11,1
12,12,1
13,13,1
DONE" && passed=$((passed + 1))

# Scénario 4: Défense urgente
total=$((total + 1))
echo -e "\n${BLUE}Scénario 4: Défense contre 4 pierres adverses${NC}"
run_scenario "Bloquer adversaire" "^(9,10|14,10)" "START 20
BOARD
10,10,2
11,10,2
12,10,2
13,10,2
DONE" && passed=$((passed + 1))

# Scénario 5: Double menace
total=$((total + 1))
echo -e "\n${BLUE}Scénario 5: Créer une double menace (3 pierres avec espaces)${NC}"
run_scenario "Double menace" "^[0-9]+,[0-9]+" "START 20
BOARD
10,10,1
11,10,1
10,11,1
11,11,1
DONE" && passed=$((passed + 1))

# Scénario 6: Position complexe
total=$((total + 1))
echo -e "\n${BLUE}Scénario 6: Position complexe avec plusieurs menaces${NC}"
run_scenario "Position complexe" "^[0-9]+,[0-9]+" "START 20
BOARD
10,10,1
11,11,1
12,12,1
9,11,2
10,11,2
11,10,2
DONE" && passed=$((passed + 1))

# Scénario 7: Coin du plateau
total=$((total + 1))
echo -e "\n${BLUE}Scénario 7: Jeu dans un coin${NC}"
run_scenario "Jeu dans coin" "^[0-9]+,[0-9]+" "START 20
BOARD
0,0,1
1,1,1
2,2,1
DONE" && passed=$((passed + 1))

# Scénario 8: Défense diagonale
total=$((total + 1))
echo -e "\n${BLUE}Scénario 8: Défense diagonale${NC}"
run_scenario "Défense diagonale" "^(9,9|14,14)" "START 20
BOARD
10,10,2
11,11,2
12,12,2
13,13,2
DONE" && passed=$((passed + 1))

# Scénario 9: Priorité attaque sur défense
total=$((total + 1))
echo -e "\n${BLUE}Scénario 9: Si on peut gagner, on attaque (pas de défense)${NC}"
run_scenario "Priorité victoire" "^(14,10)" "START 20
BOARD
10,10,1
11,10,1
12,10,1
13,10,1
5,5,2
6,5,2
7,5,2
8,5,2
DONE" && passed=$((passed + 1))

# Scénario 10: Temps de réponse
total=$((total + 1))
echo -e "\n${BLUE}Scénario 10: Test de performance (temps < 5s)${NC}"
start_time=$(date +%s.%N)
timeout 5s $AI_BINARY > /dev/null 2>&1 <<< "START 20
BOARD
10,10,1
11,11,1
12,12,1
10,11,2
11,10,2
9,12,2
DONE"
exit_code=$?
end_time=$(date +%s.%N)
duration=$(echo "$end_time - $start_time" | bc)

echo -e "    Temps d'exécution: ${GREEN}${duration}s${NC}"
if [ $exit_code -eq 0 ] && [ $(echo "$duration < 5.0" | bc) -eq 1 ]; then
    echo -e "    ${GREEN}✓ PASSÉ${NC} (< 5 secondes)"
    passed=$((passed + 1))
else
    echo -e "    ${RED}✗ ÉCHOUÉ${NC} (timeout ou > 5 secondes)"
fi

# Résumé
echo -e "\n${BLUE}========================================${NC}"
echo -e "${BLUE}   RÉSUMÉ DES TESTS${NC}"
echo -e "${BLUE}========================================${NC}"
echo -e "Tests réussis: ${GREEN}$passed${NC}/$total"

if [ $passed -eq $total ]; then
    echo -e "${GREEN}✓ Tous les tests sont passés !${NC}"
    exit 0
else
    echo -e "${RED}✗ Certains tests ont échoué${NC}"
    exit 1
fi
