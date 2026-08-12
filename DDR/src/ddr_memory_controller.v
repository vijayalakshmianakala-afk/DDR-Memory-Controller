`timescale 1ns/1ps

module ddr_memory_controller #(
    parameter ADDR_WIDTH = 8,
    parameter DATA_WIDTH = 32
)(
    input  wire                  clk,
    input  wire                  reset,

    input  wire                  write_req,
    input  wire                  read_req,

    input  wire [ADDR_WIDTH-1:0] address,
    input  wire [DATA_WIDTH-1:0] write_data,

    output reg  [DATA_WIDTH-1:0] read_data,

    output reg                   init_done,
    output reg                   ready,
    output reg                   busy,
    output reg                   read_valid
);

    // ------------------------------------------------
    // DDR Memory Model
    // ------------------------------------------------

    reg [DATA_WIDTH-1:0] memory [0:(1<<ADDR_WIDTH)-1];

    // ------------------------------------------------
    // FSM States
    // ------------------------------------------------

    localparam STATE_RESET = 3'd0;
    localparam STATE_INIT  = 3'd1;
    localparam STATE_IDLE  = 3'd2;
    localparam STATE_WRITE = 3'd3;
    localparam STATE_READ  = 3'd4;
    localparam STATE_WAIT  = 3'd5;

    reg [2:0] state;

    // ------------------------------------------------
    // Internal Registers
    // ------------------------------------------------

    reg [ADDR_WIDTH-1:0] address_reg;
    reg [DATA_WIDTH-1:0] write_data_reg;

    reg [2:0] init_counter;

    // ------------------------------------------------
    // Sequential Controller
    // ------------------------------------------------

    always @(posedge clk) begin

        if (reset) begin

            state        <= STATE_RESET;

            init_done    <= 1'b0;
            ready        <= 1'b0;
            busy         <= 1'b0;
            read_valid   <= 1'b0;

            read_data    <= {DATA_WIDTH{1'b0}};

            address_reg  <= {ADDR_WIDTH{1'b0}};
            write_data_reg <= {DATA_WIDTH{1'b0}};

            init_counter <= 3'd0;

        end

        else begin

            // Default output
            read_valid <= 1'b0;

            case (state)

                // ------------------------------------
                // RESET
                // ------------------------------------

                STATE_RESET: begin

                    busy <= 1'b1;
                    ready <= 1'b0;

                    init_counter <= 3'd0;

                    state <= STATE_INIT;

                end

                // ------------------------------------
                // INITIALIZATION
                // ------------------------------------

                STATE_INIT: begin

                    busy <= 1'b1;
                    ready <= 1'b0;

                    if (init_counter < 3'd4) begin

                        init_counter <= init_counter + 1'b1;

                    end

                    else begin

                        init_done <= 1'b1;
                        ready <= 1'b1;
                        busy <= 1'b0;

                        state <= STATE_IDLE;

                    end

                end

                // ------------------------------------
                // IDLE
                // ------------------------------------

                STATE_IDLE: begin

                    busy <= 1'b0;
                    ready <= 1'b1;

                    if (write_req) begin

                        address_reg <= address;
                        write_data_reg <= write_data;

                        busy <= 1'b1;
                        ready <= 1'b0;

                        state <= STATE_WRITE;

                    end

                    else if (read_req) begin

                        address_reg <= address;

                        busy <= 1'b1;
                        ready <= 1'b0;

                        state <= STATE_READ;

                    end

                end

                // ------------------------------------
                // WRITE
                // ------------------------------------

                STATE_WRITE: begin

                    memory[address_reg] <= write_data_reg;

                    busy <= 1'b1;
                    ready <= 1'b0;

                    state <= STATE_WAIT;

                end

                // ------------------------------------
                // READ
                // ------------------------------------

                STATE_READ: begin

                    read_data <= memory[address_reg];

                    busy <= 1'b1;
                    ready <= 1'b0;

                    read_valid <= 1'b1;

                    state <= STATE_WAIT;

                end

                // ------------------------------------
                // WAIT
                // ------------------------------------

                STATE_WAIT: begin

                    busy <= 1'b0;
                    ready <= 1'b1;

                    state <= STATE_IDLE;

                end

                default: begin

                    state <= STATE_RESET;

                end

            endcase

        end

    end

endmodule