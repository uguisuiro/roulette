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
reg [1:0]judge_led_status[5:0];
// count pending
reg count_pending=0;

// time counter
parameter count_ten_value=269999980;
parameter count_twenty_value=539999960;
reg [23:0] count_value_reg;

// staging_time_in_current_pending
always @(posedge clock) begin
    if (judge_led_status[0][1]==0) begin
        if ( count_value_reg <= count_ten_value ) begin
            count_value_reg  <= count_value_reg + 1'b1;
           
        end
        else begin
            count_value_reg  <= 23'b0;
            count_pending<=count_pending-1;
        end
    end
end
always @ (posedge clock) begin
    if (count_pending<5) begin
        if (button==1'b1) begin
            judge_led_status[count_pending]<=1;
            count_pending<=count_pending+1;
        end
    end
end

assign current_judge_led = judge_led_status[0][0];
assign one_judge_led = judge_led_status[1][0];
assign two_judge_led = judge_led_status[2][0];
assign three_judge_led = judge_led_status[3][0];
assign four_judge_led = judge_led_status[4][0];

endmodule