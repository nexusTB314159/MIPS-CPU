`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/05/22 18:27:22
// Design Name: 
// Module Name: hazard_unit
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


module hazard_unit(//Load-Use Hazard

    input wire id_ex_mem_to_reg,//ID/EX阶段的指令是否是LW

    input wire [4:0] id_ex_rt,

    input wire [4:0] if_id_rs,
    input wire [4:0] if_id_rt,

    output reg pc_write,
    output reg if_id_write,

    output reg stall
);

always @(*) begin

    if(id_ex_mem_to_reg &&
   (id_ex_rt != 5'd0) &&
   (
      (id_ex_rt == if_id_rs) ||
      (id_ex_rt == if_id_rt)
   )) begin

        pc_write    = 0;
        if_id_write = 0;

        stall       = 1;

    end
    else begin

        pc_write    = 1;
        if_id_write = 1;

        stall       = 0;

    end

end

endmodule