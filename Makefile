CXX = g++
CXXFLAGS = -std=c++17 -O3 -Wall -Wextra -pedantic
LDFLAGS = 

TARGET = pbrain-gomoku-ai
SOURCE = pbrain-gomoku-minimax.cpp
OBJ = pbrain-gomoku-minimax.o

all: $(TARGET)

$(TARGET): $(OBJ)
	$(CXX) $(CXXFLAGS) -o $@ $^ $(LDFLAGS)

$(OBJ): $(SOURCE)
	$(CXX) $(CXXFLAGS) -c $< -o $@

clean:
	rm -f $(OBJ)

fclean: clean
	rm -f $(TARGET)

re: fclean all

.PHONY: all clean fclean re
