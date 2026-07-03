`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/05/20 19:12:58
// Design Name: 
// Module Name: id_ex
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


module id_ex(

    input wire clk,
    input wire rst_n,

    // 插入bubble
    input wire stall,
 
    //================================================
    // ID输入
    //================================================

    input wire [31:0] id_pc,
    input wire [31:0] id_inst,
    input wire [31:0] id_lui_data,
    input wire [31:0] id_rdata1,
    input wire [31:0] id_rdata2,

    input wire [31:0] id_imm,

    input wire [4:0] id_rs,
    input wire [4:0] id_rt,
    input wire [4:0] id_rd,

    input wire [4:0] id_shamt,

    input wire [3:0] id_alu_op,

    input wire id_reg_dst,
    input wire id_reg_write,
    input wire id_alu_src,
    input wire id_mem_write,
    input wire id_mem_to_reg,
    input wire id_branch,
    input wire id_jump,
    input wire id_lui,
    
    //================================================
    // EX输出
    //================================================

    output reg [31:0] ex_pc,
    output reg [31:0] ex_inst,
    output reg [31:0] ex_lui_data,
    output reg [31:0] ex_rdata1,
    output reg [31:0] ex_rdata2,

    output reg [31:0] ex_imm,

    output reg [4:0] ex_rs,
    output reg [4:0] ex_rt,
    output reg [4:0] ex_rd,

    output reg [4:0] ex_shamt,

    output reg [3:0] ex_alu_op,

    output reg ex_reg_dst,
    output reg ex_reg_write,
    output reg ex_alu_src,
    output reg ex_mem_write,
    output reg ex_mem_to_reg,
    output reg ex_branch,
    output reg ex_jump,
    output reg ex_lui
);

always @(posedge clk or negedge rst_n) begin

    //================================================
    // RESET
    //================================================

    if(!rst_n) begin

        ex_pc <= 0;
        ex_inst <= 0;

        ex_rdata1 <= 0;
        ex_rdata2 <= 0;

        ex_imm <= 0;

        ex_rs <= 0;
        ex_rt <= 0;
        ex_rd <= 0;

        ex_shamt <= 0;

        ex_alu_op <= 0;

        ex_reg_dst <= 0;
        ex_reg_write <= 0;
        ex_alu_src <= 0;

        ex_mem_write <= 0;
        ex_mem_to_reg <= 0;

        ex_branch <= 0;
        ex_jump <= 0;
        ex_lui <= 0;
        ex_lui_data <= 32'b0;
    end
    
    //================================================
    // STALL -> 插入Bubble
    //================================================

    else if(stall) begin

        ex_pc <= 0;
        ex_inst <= 0;

        ex_rdata1 <= 0;
        ex_rdata2 <= 0;

        ex_imm <= 0;

        ex_rs <= 0;
        ex_rt <= 0;
        ex_rd <= 0;

        ex_shamt <= 0;

        ex_alu_op <= 0;

        ex_reg_dst <= 0;
        ex_reg_write <= 0;
        ex_alu_src <= 0;

        ex_mem_write <= 0;
        ex_mem_to_reg <= 0;

        ex_branch <= 0;
        ex_jump <= 0;
        ex_lui <= 0;
        ex_lui_data <= 32'b0;
    end

    //================================================
    // 正常流水
    //================================================

    else begin

        ex_pc <= id_pc;
        ex_inst <= id_inst;

        ex_rdata1 <= id_rdata1;
        ex_rdata2 <= id_rdata2;

        ex_imm <= id_imm;

        ex_rs <= id_rs;
        ex_rt <= id_rt;
        ex_rd <= id_rd;

        ex_shamt <= id_shamt;

        ex_alu_op <= id_alu_op;

        ex_reg_dst <= id_reg_dst;
        ex_reg_write <= id_reg_write;
        ex_alu_src <= id_alu_src;

        ex_mem_write <= id_mem_write;
        ex_mem_to_reg <= id_mem_to_reg;

        ex_branch <= id_branch;
        ex_jump <= id_jump;
        ex_lui <= id_lui;
        ex_lui_data <= id_lui_data;
    end

end

endmodule