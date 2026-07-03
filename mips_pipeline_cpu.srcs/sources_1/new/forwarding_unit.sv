`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/05/22 18:26:46
// Design Name: 
// Module Name: forwarding_unit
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


module forwarding_unit(//解决 ALU-ALU 数据相关


    input wire ex_mem_reg_write,//是否写寄存器
    input wire [4:0] ex_mem_rd,//写哪个寄存器

    input wire mem_wb_reg_write,
    input wire [4:0] mem_wb_rd,

    input wire [4:0] id_ex_rs,//rs
    input wire [4:0] id_ex_rt,//rt

    output reg [1:0] forward_a,//ALU 输入选择。
    output reg [1:0] forward_b//ALU 输入选择。
);

always @(*) begin

    // 默认不前递
    forward_a = 2'b00;
    forward_b = 2'b00;

    //================================================
    // EX hazard
    // EX/MEM -> EX
    //================================================

    if(ex_mem_reg_write &&
       (ex_mem_rd != 0) &&
       (ex_mem_rd == id_ex_rs))
       begin
        forward_a = 2'b10;
       end
    if(ex_mem_reg_write &&
       (ex_mem_rd != 0) &&
       (ex_mem_rd == id_ex_rt))
       begin 
        forward_b = 2'b10;
       end
    //================================================
    // MEM hazard
    // MEM/WB -> EX
    //================================================

    if(mem_wb_reg_write &&
       (mem_wb_rd != 0) &&
       !(ex_mem_reg_write &&
         (ex_mem_rd != 0) &&
         (ex_mem_rd == id_ex_rs)) &&
       (mem_wb_rd == id_ex_rs))
       begin
        forward_a = 2'b01;
       end
    if(mem_wb_reg_write &&
       (mem_wb_rd != 0) &&
       !(ex_mem_reg_write &&
         (ex_mem_rd != 0) &&
         (ex_mem_rd == id_ex_rt)) &&
       (mem_wb_rd == id_ex_rt))
       begin
        forward_b = 2'b01;
       end
end

endmodule