module roulette(
    // クロック
    input clock,
    // ブレッドボード上に設置したボタン
    input button,
    // 現在の変動を示すLED
    output current_judge_led,
    // 保留(次〜4つ以降)
    output one_judge_state,
    output two_judge_state,
    output three_judge_state,
    output four_judge_state
);

// LEDの状態
// 1列目LEDの状態 0=点灯 1=消灯
// 2列目変動時間 0=10s 1=20s(今回は未使用)
reg [1:0] judge_led_status[4:0];

// 初期値を設定
// 電源投入後は全てのLEDをオフにする

initial begin
    judge_led_status[0] = 2'b11;
    judge_led_status[1] = 2'b11;
    judge_led_status[2] = 2'b11;
    judge_led_status[3] = 2'b11;
    judge_led_status[4] = 2'b11;
end

// 点灯しているLEDの個数のカウント

reg [2:0]  count_pending   = 3'd0;

// タイマー用の変数
// 10秒のカウンタ
// 計算式
// 27MHzx10s=27クロック
parameter count_ten_value=270000000;
// 20秒のカウンタ
parameter count_twenty_value=540000000;
// カウントアップ
reg [28:0] count_value_reg = 29'd0;

// fpgaに入力されたボタンを内部に保存する
reg button_sync_1=1'b1;
reg button_sync_2=1'b1;

// チャタリング防止のため、ボタン入力を受けた時の待ち時間をカウント
reg [20:0] debounce_counter =21'd0;
// ボタンの入力可否の保存
reg button_lock=1'b0;
// ボタンが押された状態の保存
reg button_pressed=1'b0;

// クロックの立ち上がりに以下が実行される
always @(posedge clock) begin
// メタステーブル状態の回避のため二段に分けている
    button_sync_1<=button;
    button_sync_2<=button_sync_1;
    button_pressed<=1'b0;
    // ボタン入力が受付可能な時
    if(button_lock==1'b0) begin
        // ボタンが押された時
        if(button_sync_2==1'b0) begin
            button_pressed<=1'b1;
            button_lock<=1'b1;
            debounce_counter<=20'd0;
        end
     end
     // すでにボタン入力が不可でボタン入力が受け付けられた時
    else begin
        // ボタンが離された時
        if(button_sync_2==1'b1) begin
            // 20ms離された状態
            if(debounce_counter<20'd539999) begin
                debounce_counter<=debounce_counter+20'd1;
            end
            // 20ms以下の時
            else begin
                button_lock<=1'b0;
                debounce_counter<=20'd0;
            end
        end
        // チャタリングが起きている時は安定しないので数え直し
        else begin
            debounce_counter<=20'd0;
        end
    end
end
// クロックの立ち上がりに以下が実行される
always @(posedge clock) begin


// LEDの点灯を5個以内に収める
if(button_pressed==1'b1&&count_pending<3'd5) begin
    judge_led_status[count_pending]<=2'b00;
    count_pending<=count_pending+3'd1;
end
    // カウンターを進める
    // 当該LEDがオンの時
    if (judge_led_status[0][1]==0) begin
        // タイマーが規定変動時間を越した時当該LEDをオフにする
        if (count_value_reg >= count_ten_value - 1) begin
            count_value_reg <= 29'd0;
            count_pending <= count_pending - 3'd1;
            judge_led_status[count_pending - 3'd1] <= 2'b11;
        end
        // タイマーが規定変動時間内の時カウントを進める
        else begin
            count_value_reg <= count_value_reg + 29'd1;
        end
    end
end



// 結果をLEDに出力する
assign current_judge_led = judge_led_status[0][0];
assign one_judge_state = judge_led_status[1][0];
assign two_judge_state = judge_led_status[2][0];
assign three_judge_state = judge_led_status[3][0];
assign four_judge_state = judge_led_status[4][0];

endmodule