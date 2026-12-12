#include <iostream>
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
int main(){

    player p1("Player 1", 'A', 0);
    player p2("Player 2", 'B', 0);
 cout << "Race car(" << TrackLength <<"m) == \n\n"<< endl;
    p1.display();
    p2.display();
    return 0;
}