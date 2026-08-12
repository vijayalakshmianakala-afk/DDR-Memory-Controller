`timescale 1ns/1ps

module tb_ddr_memory_controller;

    parameter ADDR_WIDTH = 8;
    parameter DATA_WIDTH = 32;

    reg clk;
    reg reset;

    reg write_req;
    reg read_req;

    reg [ADDR_WIDTH-1:0] address;
    reg [DATA_WIDTH-1:0] write_data;

    wire [DATA_WIDTH-1:0] read_data;

    wire init_done;
    wire ready;
    wire busy;
    wire read_valid;

    // ------------------------------------------------
    // DUT
    // ------------------------------------------------

    ddr_memory_controller #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) dut (

        .clk(clk),
        .reset(reset),

        .write_req(write_req),
        .read_req(read_req),

        .address(address),
        .write_data(write_data),

        .read_data(read_data),

        .init_done(init_done),
        .ready(ready),
        .busy(busy),
        .read_valid(read_valid)
    );

    // ------------------------------------------------
    // Clock
    // ------------------------------------------------

    always #5 clk = ~clk;

    // ------------------------------------------------
    // Test Sequence
    // ------------------------------------------------

    initial begin

        clk = 1'b0;

        reset = 1'b1;

        write_req = 1'b0;
        read_req = 1'b0;

        address = 0;
        write_data = 0;

        $display("---------------------------------------");
        $display("DDR Memory Controller Simulation Started");
        $display("---------------------------------------");

        // Reset
        #20;

        reset = 1'b0;

        // Wait for initialization
        wait(init_done == 1'b1);

        $display("Initialization Complete");

        // ------------------------------------------------
        // WRITE TEST
        // ------------------------------------------------

        @(posedge clk);

        address = 8'd10;
        write_data = 32'hA5A5A5A5;

        write_req = 1'b1;

        $display(
            "WRITE: Address = %d, Data = %h",
            address,
            write_data
        );

        @(posedge clk);

        write_req = 1'b0;

        wait(ready == 1'b1);

        $display("WRITE Completed");

        // ------------------------------------------------
        // READ TEST
        // ------------------------------------------------

        @(posedge clk);

        address = 8'd10;

        read_req = 1'b1;

        $display(
            "READ: Address = %d",
            address
        );

        @(posedge clk);

        read_req = 1'b0;

        wait(read_valid == 1'b1);

        $display(
            "READ DATA = %h",
            read_data
        );

        // ------------------------------------------------
        // CHECK RESULT
        // ------------------------------------------------

        if (read_data == 32'hA5A5A5A5) begin

            $display("TEST PASSED");

        end

        else begin

            $display("TEST FAILED");

        end

        #20;

        $display("---------------------------------------");
        $display("Simulation Completed");
        $display("---------------------------------------");

        $finish;

    end

endmodule