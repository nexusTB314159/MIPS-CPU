`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/05/20 19:12:29
// Design Name: 
// Module Name: if_id
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module if_id(

    input wire clk,
    input wire rst_n,

    // ‘›Õ£–¥»Î
    input wire write_en,

    // flushøÿ÷∆
    input wire flush,

    // IFΩ◊∂Œ ‰»Î
    input wire [31:0] if_pc,
    input wire [31:0] if_inst,

    // IDΩ◊∂Œ ‰≥ˆ
    output reg [31:0] id_pc,
    output reg [31:0] id_inst
);

always @(posedge clk or negedge rst_n) begin

    //================================================
    // RESET
    //================================================

    if(!rst_n) begin

        id_pc   <= 32'b0;
        id_inst <= 32'b0;

    end

    //================================================
    // FLUSH
    //================================================

    else if(flush) begin

        id_pc   <= 32'b0;
        id_inst <= 32'b0;

    end

    //================================================
    // NORMAL WRITE
    //================================================

    else if(write_en) begin

        id_pc   <= if_pc;
        id_inst <= if_inst;

    end

end

endmodule