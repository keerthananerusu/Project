`timescale 1ns/1ps

module tb_round_robin_arbiter;

parameter WIDTH = 4;

reg clk;
reg rst_n;
reg [WIDTH-1:0] req;

wire [WIDTH-1:0] grant;
wire grant_valid;


round_robin_arbiter #(WIDTH) dut
(
    .clk(clk),
    .rst_n(rst_n),
    .req(req),
    .grant(grant),
    .grant_valid(grant_valid)
);


always #5 clk = ~clk;



integer golden_pointer;
reg [WIDTH-1:0] expected;

integer i;
integer index;
reg found;



// reset task
task reset_dut;
begin

    rst_n = 0;
    req = 0;

    golden_pointer = 0;


    repeat(2)
        @(posedge clk);


    rst_n = 1;


    @(posedge clk);

end
endtask




// calculate expected grant
task calculate_expected;
begin

    expected = 0;
    found = 0;


    for(i=0;i<WIDTH;i=i+1)
    begin

        index = golden_pointer + i;


        if(index >= WIDTH)
            index = index - WIDTH;



        if(req[index] && !found)
        begin

            expected[index] = 1'b1;
            found = 1'b1;


            if(index == WIDTH-1)
                golden_pointer = 0;
            else
                golden_pointer = index + 1;


        end

    end

end
endtask




task check;
begin


    calculate_expected();


    @(posedge clk);

    #1;


    if(grant !== expected)
    begin

        $display("---------------------");
        $display("ERROR");
        $display("REQ      = %b",req);
        $display("EXPECTED = %b",expected);
        $display("GOT      = %b",grant);
        $display("---------------------");

        $finish;

    end
    else
    begin

        $display("PASS req=%b grant=%b",
                  req,grant);

    end

end
endtask






initial begin


    $dumpfile("arbiter.vcd");
    $dumpvars(0,tb_round_robin_arbiter);


    clk = 0;


    // Test 1

    $display("\nSingle requester");

    reset_dut();

    req = 4'b0001;

    repeat(4)
        check();



    // Test 2

    $display("\nTwo requesters");

    reset_dut();

    req = 4'b0101;

    repeat(8)
        check();




    // Test 3

    $display("\nAll requesters");

    reset_dut();

    req = 4'b1111;

    repeat(8)
        check();




    // Test 4

    $display("\nRandom");

    reset_dut();


    repeat(10)
    begin

        req = $random;

        check();

    end



    $display("\n================");
    $display("ALL TESTS PASSED");
    $display("================");


    $finish;


end


endmodule