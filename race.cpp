#include <iostream>
#include <cstdlib>
#include <ctime>
#include <thread>
using namespace std;
const int TrackLength = 100;
const int screenWidth = 80;
class player{
    string name;
    char symbol;
    int position;
    public:
    player(string n, char s, int p) : name(n), symbol(s), position(p) {};
    void move(int distance){
        position += distance;
        if(position > TrackLength) position = TrackLength;
    }
    bool hasFinished() const {
        return position >= TrackLength;
    }
    void display() const {
        int screenPosition = (position * screenWidth) / TrackLength;
        string lane(screenWidth + 1, '-');
        lane[screenPosition] = symbol;
        cout << name << " |" << lane << "| FINISH\n";
    }
};
void startRace(){
    cout << "Race starting in ";
    for (int i = 3 ; i > 0; --i) {
        cout << i << " ";
        cout.flush();
        std::this_thread::sleep_for(std::chrono::seconds(1));
    }
}

void displayWinner(const player& p1, const player& p2) {
    if (p1.hasFinished() && p2.hasFinished()) {
        cout << "It's a tie!" << endl;
    } else if (p1.hasFinished()) {
        cout << "you"<< " wins!" << endl;
    } else if (p2.hasFinished()) {
        cout << "machine" << " wins!" << endl;
    }
}

int main(){
    srand(time(0));
    player p1("Player 1", 'A', 0);
    player p2("Player 2", 'B', 0);
    string input;
 cout << "Race car(" << TrackLength <<"m) == \n\n"<< endl;
    p1.display();
    p2.display();
    startRace();
    while (!p1.hasFinished() && !p2.hasFinished()) {
        cout << "\nPress Enter to move...";
        if (!getline(cin, input)) break;

        p1.move(5);               
        p2.move(3 + rand() % 5);   

        p1.display();
        p2.display();
    }
    displayWinner(p1, p2);
    return 0;
}