#include <iostream>
#include <cstdlib>
#include <ctime>
#include <chrono>
#include <thread>
#include <conio.h>
#include <algorithm>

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

int select_speed(int speed ){
     int key = _getch();
     if(key == 0 || key == 224){
        int arrow = _getch();
        if(arrow == 72){
            speed = min(speed + 1, 15);
        }
         else if (arrow == 80) {         // Down arrow
            speed = max(speed - 1, 1);  // minimum speed: 1
        }
     }
     return speed;
}

int main(){
    srand(time(0));
    int speed = 5;
    player p1("Player 1", 'A', 0);
    player p2("Player 2", 'B', 0);
    string input;
 cout << "Race car(" << TrackLength <<"m) == \n\n"<< endl;
    p1.display();
    p2.display();
    cout << "\nUse UP/DOWN arrows, then press an arrow to move." <<endl;
    startRace();
    while (!p1.hasFinished() && !p2.hasFinished()) {
         speed = select_speed(speed);
         p1.move(speed);
           p2.move(3 + rand() % 5);
        p1.display();
        p2.display();
    }
    displayWinner(p1, p2);
    return 0;
}