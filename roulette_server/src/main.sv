module roulette(
    // clock
    input clock,
    // user inputed button
    input button,
    // output current judge state
    output current_judge_led,
    // output next judge state(1~4 after)
    output [4:0] next_judge_state
);
