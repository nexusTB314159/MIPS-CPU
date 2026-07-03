`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/05/20 18:52:05
// Design Name: 
// Module Name: mips_pipeline_cpu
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
module mips_pipeline_top(

    input wire clk,
    input wire rst_n,

    output wire [31:0] pc_o,
    output wire [31:0] inst_o,

    output wire [31:0] reg_wdata_o,
    output wire [4:0]  reg_waddr_o,
    output wire        reg_we_o
);

    //====================================================
    // IF
    //====================================================

    wire [31:0] pc;
    wire [31:0] pc_next;

    wire [31:0] inst;

    //====================================================
    // IF/ID
    //====================================================

    wire [31:0] id_pc;
    wire [31:0] id_inst;

    //====================================================
    // ID
    //====================================================

    wire [4:0] rs;
    wire [4:0] rt;
    wire [4:0] rd;

    wire [4:0] shamt;

    wire [31:0] id_rdata1;
    wire [31:0] id_rdata2;

    wire [31:0] id_imm;
    wire id_branch_taken;

    wire [31:0] id_branch_target;
    wire [31:0] id_jump_target;

    wire [3:0] id_alu_op;

    wire id_reg_dst;
    wire id_reg_write;
    wire id_alu_src;
    wire id_mem_write;
    wire id_mem_to_reg;
    wire id_branch;
    wire id_jump;
    wire id_lui;
    wire [31:0] id_lui_data;

assign id_lui_data =
{
   id_inst[15:0],
    16'h0000
};
//====================================================
// BRANCH FORWARD
//====================================================

wire [31:0] branch_rdata1;
wire [31:0] branch_rdata2;
    //====================================================
    // HAZARD
    //====================================================

    wire pc_write;//允许PC更新。
    wire if_id_write;//允许IF/ID寄存器更新。

    wire stall;//流水线暂停信号。
    wire flush;//冲刷流水线。//解决 Branch/Jump 控制相关

    //====================================================
    // ID/EX
    //====================================================

    wire [31:0] ex_pc;
    wire [31:0] ex_inst;

    wire [31:0] ex_rdata1;
    wire [31:0] ex_rdata2;

    wire [31:0] ex_imm;

    wire [4:0] ex_rs;
    wire [4:0] ex_rt;
    wire [4:0] ex_rd;

    wire [4:0] ex_shamt;

    wire [3:0] ex_alu_op;

    wire ex_reg_dst;
    wire ex_reg_write;
    wire ex_alu_src;
    wire ex_mem_write;
    wire ex_mem_to_reg;
    wire ex_branch;
    wire ex_jump;
    wire ex_lui;
    wire [31:0] ex_lui_data;
    //====================================================
    // FORWARDING
    //====================================================

    wire [1:0] forward_a;//rs 数据来源
    wire [1:0] forward_b;//rt 数据来源

    wire [31:0] forward_rs_data;//真正送入ALU的 rs 数据
    wire [31:0] forward_rt_data;//真正送入ALU的 rt 数据

    //====================================================
    // EX
    //====================================================

    wire [31:0] ex_alu_a;
    wire [31:0] ex_alu_b;

    wire [31:0] ex_alu_result;

    wire [4:0] ex_write_addr;

    wire ex_branch_taken;

    wire [31:0] ex_branch_target;
    wire [31:0] ex_jump_target;

    //====================================================
    // EX/MEM
    //====================================================

    wire [31:0] mem_alu_result;
    wire [31:0] mem_rdata2;

    wire [4:0] mem_write_addr;

    wire mem_reg_write;
    wire mem_mem_write;
    wire mem_mem_to_reg;
    wire mem_lui;

    wire [31:0] mem_lui_data;

    //====================================================
    // MEM
    //====================================================

    wire [31:0] mem_ram_rdata;

    //====================================================
    // MEM/WB
    //====================================================

    wire [31:0] wb_alu_result;
    wire [31:0] wb_ram_rdata;

    wire [4:0] wb_write_addr;

    wire wb_reg_write;
    wire wb_mem_to_reg;
    wire wb_lui;

    wire [31:0] wb_lui_data;

    //====================================================
    // WB
    //====================================================

    wire [31:0] wb_wdata;

    //====================================================
    // PC
    //====================================================

    pc_reg u_pc(

        .clk(clk),
        .rst_n(rst_n),

        .en(pc_write),

        .next_pc(pc_next),

        .pc(pc)
    );

    assign pc_next =

        id_jump ? id_jump_target :

        (id_branch && id_branch_taken) ?

        id_branch_target :

        (pc + 32'd4);

    //====================================================
    // INST ROM
    //====================================================

    inst_rom u_inst_rom(

        .addr(pc[11:2]),

        .inst(inst)
    );

    //====================================================
    // FLUSH
    //====================================================

    assign flush =//解决 Branch/Jump 控制相关

        id_jump ||

        (id_branch && id_branch_taken);//当 ID 阶段确定发生跳转或分支成功时，产生 flush 信号，冲刷流水线中的错误指令。//清除已经进入 IF/ID 的错误路径指令。

    //====================================================
    // IF/ID
    //====================================================

    if_id u_if_id(

        .clk(clk),
        .rst_n(rst_n),

        .write_en(if_id_write),

        .flush(flush),

        .if_pc(pc),
        .if_inst(inst),

        .id_pc(id_pc),
        .id_inst(id_inst)
    );

    //====================================================
    // ID
    //====================================================

    assign rs = id_inst[25:21];
    assign rt = id_inst[20:16];
    assign rd = id_inst[15:11];

    assign shamt = id_inst[10:6];

    ctrl u_ctrl(

        .inst(id_inst),

        .reg_dst(id_reg_dst),

        .reg_write(id_reg_write),

        .alu_src(id_alu_src),

        .mem_write(id_mem_write),

        .mem_to_reg(id_mem_to_reg),

        .branch(id_branch),

        .jump(id_jump),

        .lui(id_lui),

        .alu_op(id_alu_op)
    );

    imm_ext u_imm_ext(

        .inst(id_inst),

        .imm(id_imm)
    );

    reg_file u_reg_file(

        .clk(clk),
        .rst_n(rst_n),

        .rs1(rs),
        .rs2(rt),

        .rd(wb_write_addr),

        .wdata(wb_wdata),

        .we(wb_reg_write),

        .rdata1(id_rdata1),
        .rdata2(id_rdata2)
    );

    //====================================================
    // HAZARD UNIT
    //====================================================

    hazard_unit u_hazard_unit(//这段代码实例化的是 冒险检测单元（，专门用于解决 Load-Use Data Hazard。

        .id_ex_mem_to_reg(ex_mem_to_reg),

        .id_ex_rt(ex_rt),

        .if_id_rs(rs),
        .if_id_rt(rt),

        .pc_write(pc_write),

        .if_id_write(if_id_write),

        .stall(stall)
    );

    //====================================================
    // ID/EX
    //====================================================

    id_ex u_id_ex(

        .clk(clk),
        .rst_n(rst_n),
       
        .stall(stall),

  
        .id_pc(id_pc),
        .id_inst(id_inst),

        .id_rdata1(id_rdata1),
        .id_rdata2(id_rdata2),

        .id_imm(id_imm),

        .id_rs(rs),
        .id_rt(rt),
        .id_rd(rd),

        .id_shamt(shamt),

        .id_alu_op(id_alu_op),

        .id_reg_dst(id_reg_dst),
        .id_reg_write(id_reg_write),
        .id_alu_src(id_alu_src),
        .id_mem_write(id_mem_write),
        .id_mem_to_reg(id_mem_to_reg),
        .id_branch(id_branch),
        .id_jump(id_jump),
        .id_lui(id_lui),
        .id_lui_data(id_lui_data),
        .ex_pc(ex_pc),
        .ex_inst(ex_inst),

        .ex_rdata1(ex_rdata1),
        .ex_rdata2(ex_rdata2),

        .ex_imm(ex_imm),

        .ex_rs(ex_rs),
        .ex_rt(ex_rt),
        .ex_rd(ex_rd),

        .ex_shamt(ex_shamt),

        .ex_alu_op(ex_alu_op),

        .ex_reg_dst(ex_reg_dst),
        .ex_reg_write(ex_reg_write),
        .ex_alu_src(ex_alu_src),
        .ex_mem_write(ex_mem_write),
        .ex_mem_to_reg(ex_mem_to_reg),
        .ex_branch(ex_branch),
        .ex_jump(ex_jump),
        .ex_lui(ex_lui),
        .ex_lui_data(ex_lui_data)
    );

    //====================================================
    // FORWARDING UNIT
    //====================================================

    forwarding_unit u_forwarding_unit(

        .ex_mem_reg_write(mem_reg_write),
        .ex_mem_rd(mem_write_addr),

        .mem_wb_reg_write(wb_reg_write),
        .mem_wb_rd(wb_write_addr),

        .id_ex_rs(ex_rs),
        .id_ex_rt(ex_rt),

        .forward_a(forward_a),
        .forward_b(forward_b)
    );

    //====================================================
    // EX
    //====================================================

    assign forward_rs_data =

        (forward_a == 2'b00) ?

        ex_rdata1 :

        (forward_a == 2'b01) ?

        wb_wdata :

        mem_alu_result;

    assign forward_rt_data =

        (forward_b == 2'b00) ?

        ex_rdata2 :

        (forward_b == 2'b01) ?

        wb_wdata :

       mem_alu_result;

    assign ex_alu_a = forward_rs_data;

    assign ex_alu_b =

        ex_alu_src ?

        ex_imm :

        forward_rt_data;

    assign ex_write_addr =

        ex_reg_dst ? ex_rd : ex_rt;

    alu u_alu(

        .a(ex_alu_a),

        .b(ex_alu_b),

        .shamt(ex_shamt),

        .op(ex_alu_op),

        .result(ex_alu_result)
    );

//====================================================
// BRANCH DATA FORWARDING
//====================================================

assign branch_rdata1 =

    (mem_reg_write &&
     (mem_write_addr != 5'd0) &&
     (mem_write_addr == rs))

        ? mem_alu_result :

    (wb_reg_write &&
     (wb_write_addr != 5'd0) &&
     (wb_write_addr == rs))

        ? wb_wdata :

          id_rdata1;


assign branch_rdata2 =

    (mem_reg_write &&
     (mem_write_addr != 5'd0) &&
     (mem_write_addr == rt))

        ? mem_alu_result :

    (wb_reg_write &&
     (wb_write_addr != 5'd0) &&
     (wb_write_addr == rt))

        ? wb_wdata :

          id_rdata2;
    branch_unit u_branch(

        .pc(id_pc),

        .imm(id_imm),

        .rdata1(branch_rdata1),
        .rdata2(branch_rdata2),

        .branch(id_branch),
        .jump(id_jump),

        .opcode(id_inst[31:26]),

        .inst(id_inst),

        .branch_taken(id_branch_taken),

        .branch_target(id_branch_target),

        .jump_target(id_jump_target)
    );

    //====================================================
    // EX/MEM
    //====================================================

    ex_mem u_ex_mem(

        .clk(clk),
        .rst_n(rst_n),
     
        
        .ex_alu_result(ex_alu_result),

        .ex_rdata2(forward_rt_data),

        .ex_write_addr(ex_write_addr),

        .ex_reg_write(ex_reg_write),
        .ex_mem_write(ex_mem_write),
        .ex_mem_to_reg(ex_mem_to_reg),

        .ex_lui(ex_lui),

       .ex_lui_data(ex_lui_data),


        .mem_alu_result(mem_alu_result),

        .mem_rdata2(mem_rdata2),

        .mem_write_addr(mem_write_addr),

        .mem_reg_write(mem_reg_write),
        .mem_mem_write(mem_mem_write),
        .mem_mem_to_reg(mem_mem_to_reg),

        .mem_lui(mem_lui),

        .mem_lui_data(mem_lui_data)
    );

    //====================================================
    // MEM
    //====================================================

    data_ram u_data_ram(

        .clk(clk),

        .addr(mem_alu_result[11:2]),

        .wdata(mem_rdata2),

        .we(mem_mem_write),

        .rdata(mem_ram_rdata)
    );

    //====================================================
    // MEM/WB
    //====================================================

    mem_wb u_mem_wb(

        .clk(clk),
        .rst_n(rst_n),

        .mem_alu_result(mem_alu_result),

        .mem_ram_rdata(mem_ram_rdata),

        .mem_write_addr(mem_write_addr),

        .mem_reg_write(mem_reg_write),
        .mem_mem_to_reg(mem_mem_to_reg),

        .mem_lui(mem_lui),

        .mem_lui_data(mem_lui_data),

        .wb_alu_result(wb_alu_result),

        .wb_ram_rdata(wb_ram_rdata),

        .wb_write_addr(wb_write_addr),

        .wb_reg_write(wb_reg_write),
        .wb_mem_to_reg(wb_mem_to_reg),

        .wb_lui(wb_lui),

        .wb_lui_data(wb_lui_data)
    );

    //====================================================
    // WB
    //====================================================

    assign wb_wdata =

        wb_lui ?

        wb_lui_data :

        wb_mem_to_reg ?

        wb_ram_rdata :

        wb_alu_result;

    //====================================================
    // DEBUG
    //====================================================

    assign pc_o = pc;

    assign inst_o = inst;

    assign reg_wdata_o =

    wb_reg_write ?

    wb_wdata :

    32'h00000000;

    assign reg_waddr_o = wb_write_addr;

    assign reg_we_o = wb_reg_write;

endmodule

