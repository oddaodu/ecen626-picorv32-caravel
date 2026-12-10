`default_nettype none

module user_project_wrapper #(
    parameter BITS = 32
) (
`ifdef USE_POWER_PINS
    inout vdda1,
    inout vdda2,
    inout vssa1,
    inout vssa2,
    inout vccd1,
    inout vccd2,
    inout vssd1,
    inout vssd2,
`endif
    // Wishbone Slave ports (Caravel Management SoC -> User Project)
    input wb_clk_i,
    input wb_rst_i,
    input wbs_stb_i,
    input wbs_cyc_i,
    input wbs_we_i,
    input [3:0] wbs_sel_i,
    input [31:0] wbs_dat_i,
    input [31:0] wbs_adr_i,
    output wbs_ack_o,
    output [31:0] wbs_dat_o,

    // Logic Analyzer Signals
    input  [127:0] la_data_in,
    output [127:0] la_data_out,
    input  [127:0] la_oenb,

    // IOs
    input  [37:0] io_in,
    output [37:0] io_out,
    output [37:0] io_oeb,

    // Analog (direct connection to GPIO pad)
    inout [28:0] analog_io,

    // Independent clock (on independent integer divider)
    input   user_clock2,

    // User maskable interrupt signals
    output [2:0] user_irq
);

    wire        mem_instr;
    wire        pcpi_valid;
    wire        pcpi_wr;
    wire [31:0] pcpi_insn;
    wire [31:0] pcpi_rs1;
    wire [31:0] pcpi_rs2;
    wire        trace_valid;
    wire [35:0] trace_data;
    wire        trap;
    wire [31:0] eoi;

    wire [31:0] wbm_adr_o;
    wire [31:0] wbm_dat_o;
    wire [3:0]  wbm_sel_o;
    wire        wbm_we_o;
    wire        wbm_cyc_o;
    wire        wbm_stb_o;

    // Instantiate Hardened picorv32_wb Macro
    picorv32_wb mprj_core (
        .wb_clk_i    (wb_clk_i),
        .wb_rst_i    (wb_rst_i),

        // Wishbone Master bus bridged to Logic Analyzer for SoC observation/response
        .wbm_adr_o   (wbm_adr_o),
        .wbm_dat_o   (wbm_dat_o),
        .wbm_dat_i   (la_data_in[31:0]),
        .wbm_we_o    (wbm_we_o),
        .wbm_sel_o   (wbm_sel_o),
        .wbm_stb_o   (wbm_stb_o),
        .wbm_cyc_o   (wbm_cyc_o),
        .wbm_ack_i   (la_data_in[32]),

        // Pico Co-Processor Interface (PCPI)
        .pcpi_valid  (pcpi_valid),
        .pcpi_insn   (pcpi_insn),
        .pcpi_rs1    (pcpi_rs1),
        .pcpi_rs2    (pcpi_rs2),
        .pcpi_wr     (pcpi_wr),
        .pcpi_rd     (la_data_in[64:33]),
        .pcpi_wait   (la_data_in[65]),
        .pcpi_ready  (la_data_in[66]),

        // IRQ & Status
        .irq         (la_data_in[98:67]),
        .eoi         (eoi),
        .trace_valid (trace_valid),
        .trace_data  (trace_data),
        .mem_instr   (mem_instr),
        .trap        (trap)
    );

    // Expose Wishbone Master outputs & execution telemetry to Logic Analyzer
    assign la_data_out[31:0]   = wbm_adr_o;
    assign la_data_out[63:32]  = wbm_dat_o;
    assign la_data_out[67:64]  = wbm_sel_o;
    assign la_data_out[68]     = wbm_we_o;
    assign la_data_out[69]     = wbm_stb_o;
    assign la_data_out[70]     = wbm_cyc_o;
    assign la_data_out[71]     = mem_instr;
    assign la_data_out[72]     = trap;
    assign la_data_out[73]     = trace_valid;
    assign la_data_out[109:74] = trace_data;
    assign la_data_out[127:110]= eoi[17:0];

    // Expose lower 32 bits of Wishbone Master address & status on Caravel GPIOs
    assign io_out[31:0]  = wbm_adr_o;
    assign io_out[32]    = wbm_cyc_o;
    assign io_out[33]    = wbm_stb_o;
    assign io_out[34]    = wbm_we_o;
    assign io_out[35]    = mem_instr;
    assign io_out[36]    = trap;
    assign io_out[37]    = trace_valid;
    assign io_oeb        = 38'b0; // Enable all 38 GPIOs as outputs

    // Tie off unused Caravel Wishbone slave & interrupt lines cleanly
    assign wbs_ack_o     = 1'b0;
    assign wbs_dat_o     = 32'b0;
    assign user_irq      = {2'b00, trap};

endmodule
`default_nettype wire
