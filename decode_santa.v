/*
Hi Chethan!

Your Secret Santa has left you a quick verification challenge instead of a regular note. Spin up a testbench for the attached santa_vault.v and capture clue_char in ASCII while clue_valid is high to reveal your clue.

To unlock the vault, drive magic_key as a 4-digit BCD value:
•	Upper Byte ([15:8]): Total clock edges (rising + falling) in 6 full clock cycles.
•	Lower Byte ([7:0]): Max unsigned decimal value of a 5-bit register minus 6.

Happy simulating!
Your Secret Santa

*/


module santa_vault (
    input  wire        clk,
    input  wire        rst_n,      // Active-low synchronous reset
    input  wire        req_valid,  // Assert high for 1 cycle to load key
    input  wire [15:0] magic_key,  // External key required to unscramble!
    output reg         clue_valid, // High when outputting valid character
    output reg  [7:0]  clue_char   // Decrypted ASCII output
);

    localparam IDLE   = 2'b00;
    localparam STREAM = 2'b01;
    localparam DONE   = 2'b10;

    reg [1:0] state;
    reg [4:0] char_idx;
    reg [7:0] lfsr;
    reg [7:0] cipher_byte;

    // ROM lookup for encrypted payload
    always @(*) begin
        case (char_idx)
            5'd0:  cipher_byte = 8'h74;
            5'd1:  cipher_byte = 8'h22;
            5'd2:  cipher_byte = 8'h89;
            5'd3:  cipher_byte = 8'hFC;
            5'd4:  cipher_byte = 8'h48;
            5'd5:  cipher_byte = 8'hC4;
            5'd6:  cipher_byte = 8'h9F;
            5'd7:  cipher_byte = 8'hD8;
            5'd8:  cipher_byte = 8'h61;
            5'd9:  cipher_byte = 8'h15;
            5'd10: cipher_byte = 8'hA2;
            5'd11: cipher_byte = 8'h5C;
            5'd12: cipher_byte = 8'h45;
            5'd13: cipher_byte = 8'h40;
            5'd14: cipher_byte = 8'h0B;
            5'd15: cipher_byte = 8'h01;
            5'd16: cipher_byte = 8'hE2;
            5'd17: cipher_byte = 8'h09;
            5'd18: cipher_byte = 8'hFD;
            5'd19: cipher_byte = 8'h4D;
            5'd20: cipher_byte = 8'h9C;
            5'd21: cipher_byte = 8'hFA;
            5'd22: cipher_byte = 8'h39;
            default: cipher_byte = 8'h00;
        endcase
    end

    // Feedback polynomial: x^8 + x^6 + x^5 + x^4 + 1
    wire lfsr_fb = lfsr[7] ^ lfsr[5] ^ lfsr[4] ^ lfsr[3];

    always @(posedge clk) begin
        if (!rst_n) begin
            state      <= IDLE;
            char_idx   <= 5'd0;
            lfsr       <= 8'h00;
            clue_valid <= 1'b0;
            clue_char  <= 8'h00;
        end else begin
            case (state)
                IDLE: begin
                    clue_valid <= 1'b0;
                    clue_char  <= 8'h00;
                    char_idx   <= 5'd0;
                    if (req_valid) begin
                        // Seed LFSR from external magic_key
                        lfsr  <= ((magic_key[15:8] ^ magic_key[7:0]) == 8'h00) ? 
                                  8'hAC : (magic_key[15:8] ^ magic_key[7:0]);
                        state <= STREAM;
                    end
                end

                STREAM: begin
                    clue_valid <= 1'b1;
                    clue_char  <= cipher_byte ^ lfsr;
                    lfsr       <= {lfsr[6:0], lfsr_fb};

                    if (char_idx == 5'd22) begin
                        state <= DONE;
                    end else begin
                        char_idx <= char_idx + 1'b1;
                    end
                end

                DONE: begin
                    clue_valid <= 1'b0;
                    clue_char  <= 8'h00;
                end
            endcase
        end
    end

endmodule
