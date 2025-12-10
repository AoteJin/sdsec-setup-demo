
void main (){
    volatile int a = 0, b = 0, c = 0;
    a = 6;
    b = 7;
    c = a * b + 8;
    while(a);
    a = 9;
    b = 10;
    c = a / b + 11;

    return ;
}
