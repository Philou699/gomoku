#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <cctype>
#include <vector>
#include <utility>
#include <algorithm>
#include <limits>

//gomoku IA avec l'algo minimax
class GomokuBrain {
public:
    GomokuBrain() : board_size_(0) {}

    void initializeBoard(int size)
    {
        board_size_ = size;
        board_.assign(size, std::vector<int>(size, 0));
    }

    int boardSize() const { return board_size_; }

    bool isValidMove(int x, int y) const
    {
        return x >= 0 && y >= 0 && x < board_size_ && y < board_size_ && board_[y][x] == 0;
    }

    void makeMove(int x, int y, int player)
    {
        if (isValidMove(x, y))
            board_[y][x] = player;
    }

    void undoMove(int x, int y)
    {
        if (x >= 0 && y >= 0 && x < board_size_ && y < board_size_)
            board_[y][x] = 0;
    }

    std::pair<int, int> findBestMove()
    {
        if (board_size_ == 0)
            return {0, 0};

        //1er move: viser le centre
        if (isEmpty())
            return {board_size_ / 2, board_size_ / 2};

        auto candidates = getCandidateMoves();
        if (candidates.empty())
            return {board_size_ / 2, board_size_ / 2};

        //utilise minimax pour truver le meilleu mouvement
        int best_score = std::numeric_limits<int>::min();
        std::pair<int, int> best_move = candidates[0];

        for (const auto& move : candidates) {
            board_[move.second][move.first] = 1;
            
            int score = minimax(3, false, std::numeric_limits<int>::min(), std::numeric_limits<int>::max());
            
            board_[move.second][move.first] = 0;

            if (score > best_score) {
                best_score = score;
                best_move = move;
            }
        }
        return best_move;
    }

private:
    bool isEmpty() const {
        for (const auto& row : board_) {
            for (int cell : row) {
                if (cell != 0)
                    return false;
            }
        }
        return true;
    }

    int minimax(int depth, bool is_maximizing, int alpha, int beta) {
        int winner = checkWinner();
        if (winner == 1) return 100000 + depth;
        if (winner == 2) return -100000 - depth;
        if (depth == 0) return evaluateBoard();

        auto moves = getCandidateMoves();
        if (moves.empty()) return evaluateBoard();

        if (is_maximizing) {
            int max_eval = std::numeric_limits<int>::min();
            for (const auto& move : moves) {
                board_[move.second][move.first] = 1;
                int eval = minimax(depth - 1, false, alpha, beta);
                board_[move.second][move.first] = 0;
                
                max_eval = std::max(max_eval, eval);
                alpha = std::max(alpha, eval);
                if (beta <= alpha) break;
            }
            return max_eval;
        } else {
            int min_eval = std::numeric_limits<int>::max();
            for (const auto& move : moves) {
                board_[move.second][move.first] = 2;
                int eval = minimax(depth - 1, true, alpha, beta);
                board_[move.second][move.first] = 0;
                
                min_eval = std::min(min_eval, eval);
                beta = std::min(beta, eval);
                if (beta <= alpha) break;
            }
            return min_eval;
        }
    }
    //regard si quelquun à gagné (returns 0=none, 1=player1, 2=player2)
    int checkWinner() const {
        const int dx[] = {1, 0, 1, 1};
        const int dy[] = {0, 1, 1, -1};

        for (int y = 0; y < board_size_; ++y) {
            for (int x = 0; x < board_size_; ++x) {
                int player = board_[y][x];
                if (player == 0) continue;

                for (int dir = 0; dir < 4; ++dir) {
                    int count = 1;
                    int nx = x + dx[dir];
                    int ny = y + dy[dir];
                    
                    while (nx >= 0 && ny >= 0 && nx < board_size_ && ny < board_size_ && 
                           board_[ny][nx] == player) {
                        count++;
                        if (count >= 5) return player;
                        nx += dx[dir];
                        ny += dy[dir];
                    }
                }
            }
        }
        return 0;
    }

    int evaluateBoard() {
        int score = 0;
        const int dx[] = {1, 0, 1, 1};
        const int dy[] = {0, 1, 1, -1};

        for (int y = 0; y < board_size_; ++y) {
            for (int x = 0; x < board_size_; ++x) {
                if (board_[y][x] == 0)
                    continue;

                for (int dir = 0; dir < 4; ++dir) {
                    if (board_[y][x] == 1) {
                        score += evaluateLine(x, y, dx[dir], dy[dir], 1);
                    } else {
                        score -= evaluateLine(x, y, dx[dir], dy[dir], 2);
                    }
                }
            }
        }
        return score;
    }

    int evaluateLine(int x, int y, int dx, int dy, int player) const {
        int count = 0;
        int open_ends = 0;
        int nx = x;
        int ny = y;

        while (nx >= 0 && ny >= 0 && nx < board_size_ && ny < board_size_ && 
               board_[ny][nx] == player) {
            count++;
            nx += dx;
            ny += dy;
        }
        
        if (nx >= 0 && ny >= 0 && nx < board_size_ && ny < board_size_ && board_[ny][nx] == 0)
            open_ends++;

        nx = x - dx;
        ny = y - dy;
        while (nx >= 0 && ny >= 0 && nx < board_size_ && ny < board_size_ && 
               board_[ny][nx] == player) {
            count++;
            nx -= dx;
            ny -= dy;
        }
        
        if (nx >= 0 && ny >= 0 && nx < board_size_ && ny < board_size_ && board_[ny][nx] == 0)
            open_ends++;

        if (count >= 5) return 100000;
        if (count == 4 && open_ends == 2) return 10000;
        if (count == 4 && open_ends == 1) return 5000;
        if (count == 3 && open_ends == 2) return 1000;
        if (count == 3 && open_ends == 1) return 500;
        if (count == 2 && open_ends == 2) return 100;
        if (count == 2 && open_ends == 1) return 50;
        return
            count * 10;
    }

    std::vector<std::pair<int, int>> getCandidateMoves() {
        std::vector<std::pair<int, int>> candidates;
        std::vector<std::vector<bool>> visited(board_size_, std::vector<bool>(board_size_, false));

        for (int y = 0; y < board_size_; ++y) {
            for (int x = 0; x < board_size_; ++x) {
                if (board_[y][x] != 0) {
                    for (int dy = -2; dy <= 2; ++dy) {
                        for (int dx = -2; dx <= 2; ++dx) {
                            int nx = x + dx;
                            int ny = y + dy;
                            if (nx >= 0 && ny >= 0 && nx < board_size_ && ny < board_size_ &&
                                board_[ny][nx] == 0 && !visited[ny][nx]) {
                                candidates.push_back({nx, ny});
                                visited[ny][nx] = true;
                            }
                        }
                    }
                }
            }
        }
        if (candidates.size() > 20) {
            std::sort(candidates.begin(), candidates.end(), 
                [this](const auto& a, const auto& b) {
                    return quickEval(a.first, a.second) > quickEval(b.first, b.second);
                });
            candidates.resize(20);
        }

        return candidates;
    }

    int quickEval(int x, int y) const {
        int score = 0;
        const int dx[] = {1, 0, 1, 1};
        const int dy[] = {0, 1, 1, -1};

        for (int dir = 0; dir < 4; ++dir) {
            score += countLine(x, y, dx[dir], dy[dir], 1) * 100;
            score += countLine(x, y, dx[dir], dy[dir], 2) * 80;
        }

        int center = board_size_ / 2;
        score += (board_size_ - std::abs(x - center) - std::abs(y - center)) * 10;

        return score;
    }

    int countLine(int x, int y, int dx, int dy, int player) const {
        int count = 0;
        int nx = x + dx, ny = y + dy;
        while (nx >= 0 && ny >= 0 && nx < board_size_ && ny < board_size_ && board_[ny][nx] == player) {
            count++;
            nx += dx;
            ny += dy;
        }
        nx = x - dx;
        ny = y - dy;
        while (nx >= 0 && ny >= 0 && nx < board_size_ && ny < board_size_ && board_[ny][nx] == player) {
            count++;
            nx -= dx;
            ny -= dy;
        }
        return count;
    }

    int board_size_;
    std::vector<std::vector<int>> board_;
};

static GomokuBrain brain;

static void trim(char* str) {
    if (!str)
        return;
    int len = strlen(str);

    while (len > 0 && (str[len-1] == '\r' || str[len-1] == '\n' || 
           str[len-1] == ' ' || str[len-1] == '\t')) {
        str[--len] = '\0';
    }
}

static void toUpper(char* str) {
    for (int i = 0; str[i]; i++)
        str[i] = toupper(str[i]);
}

int main() {
    setbuf(stdin, NULL);
    setbuf(stdout, NULL);
    
    char line[256];
    char command[32];
    
    while (fgets(line, sizeof(line), stdin)) {
        trim(line);
        if (strlen(line) == 0)
            continue;
        
        if (sscanf(line, "%s", command) != 1)
            continue;
        toUpper(command);
        
        if (strcmp(command, "START") == 0) {
            int size;
            if (sscanf(line, "START %d", &size) == 1 && size >= 5) {
                brain.initializeBoard(size);
                printf("OK\n");
                fflush(stdout);
            } else {
                printf("ERROR Invalid size\n");
                fflush(stdout);
            }
        }
        else if (strcmp(command, "BEGIN") == 0) {
            auto move = brain.findBestMove();
            brain.makeMove(move.first, move.second, 1);
            printf("%d,%d\n", move.first, move.second);
            fflush(stdout);
        }
        else if (strcmp(command, "TURN") == 0) {
            int x, y;
            if (sscanf(line, "TURN %d,%d", &x, &y) == 2) {
                brain.makeMove(x, y, 2);
                auto move = brain.findBestMove();
                brain.makeMove(move.first, move.second, 1);
                printf("%d,%d\n", move.first, move.second);
                fflush(stdout);
            } else {
                printf("ERROR Invalid coordinates\n");
                fflush(stdout);
            }
        }
        else if (strcmp(command, "BOARD") == 0) {
            while (fgets(line, sizeof(line), stdin)) {
                trim(line);
                if (strcmp(line, "DONE") == 0) break;
                if (strlen(line) == 0) continue;
                
                int x, y, player;
                if (sscanf(line, "%d,%d,%d", &x, &y, &player) == 3) {
                    if (player == 3) player = 2;
                    brain.makeMove(x, y, player);
                }
            }
            
            auto move = brain.findBestMove();
            brain.makeMove(move.first, move.second, 1);
            printf("%d,%d\n", move.first, move.second);
            fflush(stdout);
        }
        else if (strcmp(command, "ABOUT") == 0) {
            printf("name=\"Gomoku AI\", version=\"3.0\", author=\"Hugodu69\", country=\"FR\"\n");
            fflush(stdout);
        }
        else if (strcmp(command, "INFO") == 0) {
            //ignore
        }
        else if (strcmp(command, "RESTART") == 0) {
            if (brain.boardSize() > 0) {
                brain.initializeBoard(brain.boardSize());
                printf("OK\n");
            } else {
                printf("ERROR Not initialized\n");
            }
            fflush(stdout);
        }
        else if (strcmp(command, "END") == 0) {
            break;
        }
        else {
            printf("UNKNOWN %s\n", command);
            fflush(stdout);
        }
    }
    return 0;
}
