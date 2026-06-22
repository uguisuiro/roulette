module roulette(
    // clock
    input clock,
    // user inputed button
    input button,
    // output current judge state
    output current_judge_led,
    // output next judge state(1~4 after)
    output one_judge_state,
    output two_judge_state,
    output three_judge_state,
    output four_judge_state

);
// light color status
reg judge_led_status[5:0];
// count pending
reg count_pending=0;

always @ (posedge clock) begin
    if (count_pending<5) begin
        if (button==1'b1) begin
            judge_led_status[count_pending]<=1;
            count_pending<=count_pending+1;
        end
    end
end

assign current_judge_led = judge_led_status[0];
assign one_judge_led = judge_led_status[1];
assign two_judge_led = judge_led_status[2];
assign three_judge_led = judge_led_status[3];
assign four_judge_led = judge_led_status[4];

endmodule