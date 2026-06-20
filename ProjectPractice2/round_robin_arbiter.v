`timescale 1ns/1ps

module round_robin_arbiter #(
    parameter integer WIDTH = 16
)(
    input  wire clk,
    input  wire rst_n,

    input  wire [WIDTH-1:0] req,

    output reg [WIDTH-1:0] grant,
    output reg grant_valid
);


    localparam PTR_WIDTH = $clog2(WIDTH);

    reg [PTR_WIDTH-1:0] pointer;
    reg [PTR_WIDTH-1:0] next_pointer;

    integer i;
    integer index;
    reg found;



    // Grant logic
    always @(*) begin

        grant = 0;
        grant_valid = 0;

        next_pointer = pointer;

        found = 0;


        for(i=0;i<WIDTH;i=i+1)
        begin

            index = pointer + i;


            if(index >= WIDTH)
                index = index - WIDTH;


            if(req[index] && !found)
            begin

                grant[index] = 1'b1;
                grant_valid = 1'b1;

                found = 1;


                if(index == WIDTH-1)
                    next_pointer = 0;
                else
                    next_pointer = index + 1;

            end

        end

    end




    // Pointer register
    always @(posedge clk)
    begin

        if(!rst_n)

            pointer <= 0;


        else if(grant_valid)

            pointer <= next_pointer;

    end


endmodule