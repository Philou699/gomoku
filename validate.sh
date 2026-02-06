#!/bin/bash

# Script de validation finale avant soumission
GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}   VALIDATION FINALE - GOMOKU AI${NC}"
echo -e "${BLUE}========================================${NC}\n"

all_good=true

# 1. Vérifier la compilation
echo -e "${YELLOW}[1/7]${NC} Vérification de la compilation..."
make re > /dev/null 2>&1
if [ $? -eq 0 ]; then
    echo -e "      ${GREEN}✓ Compilation réussie${NC}"
else
    echo -e "      ${RED}✗ Erreur de compilation${NC}"
    all_good=false
fi

# 2. Vérifier le nom du binaire
echo -e "${YELLOW}[2/7]${NC} Vérification du nom du binaire..."
if [ -f "./pbrain-gomoku-ai" ]; then
    echo -e "      ${GREEN}✓ Binaire 'pbrain-gomoku-ai' trouvé${NC}"
else
    echo -e "      ${RED}✗ Binaire 'pbrain-gomoku-ai' manquant${NC}"
    all_good=false
fi

# 3. Vérifier le Makefile
echo -e "${YELLOW}[3/7]${NC} Vérification du Makefile..."
missing_rules=""
for rule in all clean fclean re; do
    if ! grep -q "^${rule}:" Makefile 2>/dev/null; then
        missing_rules="$missing_rules $rule"
    fi
done
if [ -z "$missing_rules" ]; then
    echo -e "      ${GREEN}✓ Toutes les règles présentes (all, clean, fclean, re)${NC}"
else
    echo -e "      ${RED}✗ Règles manquantes:$missing_rules${NC}"
    all_good=false
fi

# 4. Vérifier qu'il n'y a pas de fichiers objets
echo -e "${YELLOW}[4/7]${NC} Vérification des fichiers inutiles..."
make clean > /dev/null 2>&1
obj_files=$(find . -name "*.o" -o -name "*~" -o -name "*.swp" 2>/dev/null)
if [ -z "$obj_files" ]; then
    echo -e "      ${GREEN}✓ Pas de fichiers inutiles (*.o, *~, etc.)${NC}"
else
    echo -e "      ${RED}✗ Fichiers à supprimer trouvés:${NC}"
    echo "$obj_files" | sed 's/^/        /'
    all_good=false
fi

# 5. Test du protocole de base
echo -e "${YELLOW}[5/7]${NC} Test du protocole de base..."
test_result=$(echo -e "START 20\nBEGIN\nEND" | timeout 2s ./pbrain-gomoku-ai 2>&1)
if echo "$test_result" | grep -q "OK" && echo "$test_result" | grep -qE "^[0-9]+,[0-9]+"; then
    echo -e "      ${GREEN}✓ Protocole fonctionnel${NC}"
else
    echo -e "      ${RED}✗ Problème avec le protocole${NC}"
    all_good=false
fi

# 6. Test de performance
echo -e "${YELLOW}[6/7]${NC} Test de performance (< 5 secondes)..."
start=$(date +%s.%N)
timeout 5s ./pbrain-gomoku-ai > /dev/null 2>&1 <<< "START 20
BOARD
10,10,1
11,11,1
12,12,1
DONE"
exit_code=$?
end=$(date +%s.%N)
duration=$(echo "$end - $start" | bc 2>/dev/null || echo "0")

if [ $exit_code -eq 0 ]; then
    echo -e "      ${GREEN}✓ Performance OK (${duration}s < 5s)${NC}"
else
    echo -e "      ${RED}✗ Timeout ou erreur${NC}"
    all_good=false
fi

# 7. Vérifier le fichier .brawl (optionnel)
echo -e "${YELLOW}[7/7]${NC} Vérification du fichier .brawl (optionnel)..."
if [ -f ".brawl" ]; then
    brawl_name=$(cat .brawl)
    if echo "$brawl_name" | grep -qE "^[a-zA-Z0-9 _-]{5,16}$"; then
        echo -e "      ${GREEN}✓ Fichier .brawl valide: '$brawl_name'${NC}"
    else
        echo -e "      ${YELLOW}⚠ Fichier .brawl invalide (5-16 chars, alphanumériques)${NC}"
    fi
else
    echo -e "      ${YELLOW}⚠ Pas de fichier .brawl (optionnel pour le tournoi)${NC}"
fi

# Résumé
echo -e "\n${BLUE}========================================${NC}"
if $all_good; then
    echo -e "${GREEN}✓✓✓ PROJET PRÊT POUR LA SOUMISSION ✓✓✓${NC}"
    echo -e "${BLUE}========================================${NC}\n"
    
    echo -e "${GREEN}Checklist finale:${NC}"
    echo -e "  ${GREEN}✓${NC} Compilation sans erreurs"
    echo -e "  ${GREEN}✓${NC} Binaire correct: pbrain-gomoku-ai"
    echo -e "  ${GREEN}✓${NC} Makefile complet"
    echo -e "  ${GREEN}✓${NC} Protocole fonctionnel"
    echo -e "  ${GREEN}✓${NC} Performance < 5 secondes"
    echo -e "  ${GREEN}✓${NC} Pas de fichiers inutiles"
    
    echo -e "\n${YELLOW}Commandes pour soumettre:${NC}"
    echo -e "  git add ."
    echo -e "  git commit -m \"Gomoku AI ready\""
    echo -e "  git push"
    
    exit 0
else
    echo -e "${RED}✗✗✗ DES PROBLÈMES DÉTECTÉS ✗✗✗${NC}"
    echo -e "${BLUE}========================================${NC}"
    echo -e "\n${RED}Corrigez les erreurs ci-dessus avant de soumettre.${NC}\n"
    exit 1
fi
