// Created by prof. Mingu Kang @VVIP Lab in UCSD ECE department
// Please do not spread this code without permission
`timescale 1ns/1ps

module core_tb;

parameter bw = 4;
parameter psum_bw = 16;
parameter len_kij = 9;
parameter len_onij = 16;
parameter col = 8;
parameter row = 8;
parameter len_nij = 36;

parameter acc_base  = 512;   // psum SRAM address of the accumulated outputs
parameter relu_base = 768;   // psum SRAM address of the outputs after ReLU

reg clk = 0;
reg reset = 1;

wire [35:0] inst_q;

reg [1:0]  inst_w_q = 0;
reg [bw*row-1:0] D_xmem_q = 0;
reg CEN_xmem = 1;
reg WEN_xmem = 1;
reg [10:0] A_xmem = 0;
reg CEN_xmem_q = 1;
reg WEN_xmem_q = 1;
reg [10:0] A_xmem_q = 0;
reg CEN_pmem = 1;
reg WEN_pmem = 1;
reg [10:0] A_pmem = 0;
reg CEN_pmem_q = 1;
reg WEN_pmem_q = 1;
reg [10:0] A_pmem_q = 0;
reg ofifo_rd_q = 0;
reg ififo_wr_q = 0;
reg ififo_rd_q = 0;
reg l0_rd_q = 0;
reg l0_wr_q = 0;
reg execute_q = 0;
reg load_q = 0;
reg acc_q = 0;
reg acc = 0;
reg sfp_wr_q = 0;
reg sfp_wr = 0;
reg relu_q = 0;
reg relu = 0;

reg [1:0]  inst_w;
reg [bw*row-1:0] D_xmem;
reg [psum_bw*col-1:0] answer;


reg ofifo_rd;
reg ififo_wr;
reg ififo_rd;
reg l0_rd;
reg l0_wr;
reg execute;
reg load;
reg [8*30:1] stringvar;
reg [8*30:1] w_file_name;
wire ofifo_valid;
wire [col*psum_bw-1:0] sfp_out;

integer x_file, x_scan_file ; // file_handler
integer w_file, w_scan_file ; // file_handler
integer acc_file, acc_scan_file ; // file_handler
integer out_file, out_scan_file ; // file_handler
integer psum_file, psum_scan_file ; // file_handler
integer captured_data;
integer t, i, j, k, kij;
integer error, psum_error, total_cycle;
integer n_gold, c;
reg [psum_bw*col-1:0] psum_gold [0:len_kij*len_nij-1];  // psum.txt
reg [10:0] acc_addr [0:len_onij*len_kij-1];              // acc_address.txt
reg [psum_bw*col-1:0] exp_acc [0:len_onij-1];            // expected output after accumulation (from psum.txt)
reg [psum_bw*col-1:0] exp_relu [0:len_onij-1];           // expected output after ReLU (from psum.txt)
reg signed [psum_bw-1:0] lane_sum;
reg psum_is_final;   // psum.txt holds only the final (ReLU) outputs, not the per-kij psums

assign inst_q[35] = relu_q;
assign inst_q[34] = sfp_wr_q;
assign inst_q[33] = acc_q;
assign inst_q[32] = CEN_pmem_q;
assign inst_q[31] = WEN_pmem_q;
assign inst_q[30:20] = A_pmem_q;
assign inst_q[19]   = CEN_xmem_q;
assign inst_q[18]   = WEN_xmem_q;
assign inst_q[17:7] = A_xmem_q;
assign inst_q[6]   = ofifo_rd_q;
assign inst_q[5]   = ififo_wr_q;
assign inst_q[4]   = ififo_rd_q;
assign inst_q[3]   = l0_rd_q;
assign inst_q[2]   = l0_wr_q;
assign inst_q[1]   = execute_q;
assign inst_q[0]   = load_q;


core  #(.bw(bw), .col(col), .row(row)) core_instance (
	.clk(clk),
	.inst(inst_q),
	.ofifo_valid(ofifo_valid),
        .D_xmem(D_xmem_q),
        .sfp_out(sfp_out),
	.reset(reset));


initial begin

  inst_w   = 0;
  D_xmem   = 0;
  CEN_xmem = 1;
  WEN_xmem = 1;
  A_xmem   = 0;
  ofifo_rd = 0;
  ififo_wr = 0;
  ififo_rd = 0;
  l0_rd    = 0;
  l0_wr    = 0;
  execute  = 0;
  load     = 0;

  $dumpfile("core_tb.vcd");
  $dumpvars(0,core_tb);

  x_file = $fopen("activation.txt", "r");
  // Following three lines are to remove the first three comment lines of the file
  x_scan_file = $fscanf(x_file,"%s", captured_data);
  x_scan_file = $fscanf(x_file,"%s", captured_data);
  x_scan_file = $fscanf(x_file,"%s", captured_data);

  //////// Reset /////////
  #0.5 clk = 1'b0;   reset = 1;
  #0.5 clk = 1'b1;

  for (i=0; i<10 ; i=i+1) begin
    #0.5 clk = 1'b0;
    #0.5 clk = 1'b1;
  end

  #0.5 clk = 1'b0;   reset = 0;
  #0.5 clk = 1'b1;

  #0.5 clk = 1'b0;
  #0.5 clk = 1'b1;
  /////////////////////////

  /////// Activation data writing to memory ///////
  for (t=0; t<len_nij; t=t+1) begin
    #0.5 clk = 1'b0;  x_scan_file = $fscanf(x_file,"%32b", D_xmem); WEN_xmem = 0; CEN_xmem = 0; if (t>0) A_xmem = A_xmem + 1;
    #0.5 clk = 1'b1;
  end

  #0.5 clk = 1'b0;  WEN_xmem = 1;  CEN_xmem = 1; A_xmem = 0;
  #0.5 clk = 1'b1;

  $fclose(x_file);
  /////////////////////////////////////////////////


  for (kij=0; kij<9; kij=kij+1) begin  // kij loop

    case(kij)
     0: w_file_name = "weight_kij0.txt";
     1: w_file_name = "weight_kij1.txt";
     2: w_file_name = "weight_kij2.txt";
     3: w_file_name = "weight_kij3.txt";
     4: w_file_name = "weight_kij4.txt";
     5: w_file_name = "weight_kij5.txt";
     6: w_file_name = "weight_kij6.txt";
     7: w_file_name = "weight_kij7.txt";
     8: w_file_name = "weight_kij8.txt";
    endcase


    w_file = $fopen(w_file_name, "r");
    // Following three lines are to remove the first three comment lines of the file
    w_scan_file = $fscanf(w_file,"%s", captured_data);
    w_scan_file = $fscanf(w_file,"%s", captured_data);
    w_scan_file = $fscanf(w_file,"%s", captured_data);

    #0.5 clk = 1'b0;   reset = 1;
    #0.5 clk = 1'b1;

    for (i=0; i<10 ; i=i+1) begin
      #0.5 clk = 1'b0;
      #0.5 clk = 1'b1;
    end

    #0.5 clk = 1'b0;   reset = 0;
    #0.5 clk = 1'b1;

    #0.5 clk = 1'b0;
    #0.5 clk = 1'b1;





    /////// Kernel data writing to memory ///////

    A_xmem = 11'b10000000000;

    for (t=0; t<col; t=t+1) begin
      #0.5 clk = 1'b0;  w_scan_file = $fscanf(w_file,"%32b", D_xmem); WEN_xmem = 0; CEN_xmem = 0; if (t>0) A_xmem = A_xmem + 1;
      #0.5 clk = 1'b1;
    end

    #0.5 clk = 1'b0;  WEN_xmem = 1;  CEN_xmem = 1; A_xmem = 0;
    #0.5 clk = 1'b1;
    $fclose(w_file);
    /////////////////////////////////////



    /////// Kernel data writing to L0 ///////
    // SRAM output is valid one cycle after the read address, so l0_wr follows A_xmem by one cycle
    for (t=0; t<col+1; t=t+1) begin
      #0.5 clk = 1'b0;
        if (t<col) begin CEN_xmem = 0; WEN_xmem = 1; A_xmem = 11'b10000000000 + t; end
        else       begin CEN_xmem = 1; WEN_xmem = 1; end
        l0_wr = (t>0);
      #0.5 clk = 1'b1;
    end

    #0.5 clk = 1'b0;  l0_wr = 0; A_xmem = 0;
    #0.5 clk = 1'b1;
    /////////////////////////////////////



    /////// Kernel loading to PEs ///////
    // PE j of a row keeps the j-th weight of the stream; a row of col PEs needs 2*col-1 cycles
    for (t=0; t<2*col-1; t=t+1) begin
      #0.5 clk = 1'b0;  load = 1; l0_rd = 1;
      #0.5 clk = 1'b1;
    end
    /////////////////////////////////////



    ////// provide some intermission to clear up the kernel loading ///
    #0.5 clk = 1'b0;  load = 0; l0_rd = 0;
    #0.5 clk = 1'b1;


    for (i=0; i<10 ; i=i+1) begin
      #0.5 clk = 1'b0;
      #0.5 clk = 1'b1;
    end
    /////////////////////////////////////



    /////// Activation data writing to L0 ///////
    for (t=0; t<len_nij+1; t=t+1) begin
      #0.5 clk = 1'b0;
        if (t<len_nij) begin CEN_xmem = 0; WEN_xmem = 1; A_xmem = t; end
        else           begin CEN_xmem = 1; WEN_xmem = 1; end
        l0_wr = (t>0);
      #0.5 clk = 1'b1;
    end

    #0.5 clk = 1'b0;  l0_wr = 0; A_xmem = 0;
    #0.5 clk = 1'b1;
    /////////////////////////////////////



    /////// Execution ///////
    for (t=0; t<len_nij; t=t+1) begin
      #0.5 clk = 1'b0;  execute = 1; l0_rd = 1;
      #0.5 clk = 1'b1;
    end

    #0.5 clk = 1'b0;  execute = 0; l0_rd = 0;
    #0.5 clk = 1'b1;

    // wait until the last psum leaves the array
    for (i=0; i<row+col+4 ; i=i+1) begin
      #0.5 clk = 1'b0;
      #0.5 clk = 1'b1;
    end
    /////////////////////////////////////



    //////// OFIFO READ ////////
    // Ideally, OFIFO should be read while execution, but we have enough ofifo
    // depth so we can fetch out after execution.
    // The OFIFO read pointer moves two cycles after ofifo_rd, so the psum SRAM write follows by one cycle.
    for (t=0; t<len_nij+1; t=t+1) begin
      #0.5 clk = 1'b0;
        ofifo_rd = (t<len_nij);
        if (t>0) begin CEN_pmem = 0; WEN_pmem = 0; A_pmem = kij*len_nij + t-1; end
      #0.5 clk = 1'b1;
    end

    #0.5 clk = 1'b0;  ofifo_rd = 0; CEN_pmem = 1; WEN_pmem = 1; A_pmem = 0;
    #0.5 clk = 1'b1;
    /////////////////////////////////////


  end  // end of kij loop

  for (t=0; t<2; t=t+1) begin
    #0.5 clk = 1'b0;
    #0.5 clk = 1'b1;
  end


  ////////// Read the golden files /////////
  // psum.txt: the psums of every kernel position (line kij*len_nij+nij = psum SRAM address).
  // The expected outputs after accumulation and after ReLU are computed here from psum.txt,
  // so the testbench needs only activation.txt, weight_kij0..8.txt, psum.txt (+ acc_address.txt, the fixed address map).
  // If psum.txt instead holds only the len_onij final outputs, it is used as the expected ReLU output.
  psum_file = $fopen("psum.txt", "r");
  psum_scan_file = $fscanf(psum_file,"%s", answer);
  psum_scan_file = $fscanf(psum_file,"%s", answer);
  psum_scan_file = $fscanf(psum_file,"%s", answer);
  n_gold = 0;
  psum_scan_file = 1;
  while (psum_scan_file == 1 && n_gold < len_kij*len_nij) begin
    psum_scan_file = $fscanf(psum_file,"%128b", answer);
    if (psum_scan_file == 1) begin psum_gold[n_gold] = answer; n_gold = n_gold + 1; end
  end
  $fclose(psum_file);
  psum_is_final = (n_gold == len_onij);

  acc_file = $fopen("acc_address.txt", "r");
  acc_scan_file = $fscanf(acc_file,"%s", captured_data);
  acc_scan_file = $fscanf(acc_file,"%s", captured_data);
  acc_scan_file = $fscanf(acc_file,"%s", captured_data);
  for (i=0; i<len_onij*len_kij; i=i+1) acc_scan_file = $fscanf(acc_file,"%11b", acc_addr[i]);
  $fclose(acc_file);

  for (i=0; i<len_onij; i=i+1) begin
    if (psum_is_final) begin
      exp_acc[i]  = 0;
      exp_relu[i] = psum_gold[i];
    end
    else begin
      for (c=0; c<col; c=c+1) begin
        lane_sum = 0;
        for (j=0; j<len_kij; j=j+1) lane_sum = lane_sum + psum_gold[acc_addr[i*len_kij+j]][c*psum_bw +: psum_bw];
        exp_acc[i][c*psum_bw +: psum_bw]  = lane_sum;
        exp_relu[i][c*psum_bw +: psum_bw] = (lane_sum < 0) ? 0 : lane_sum;
      end
    end
  end
  //////////////////////////////////


  ////////// Check the psums stored in the psum SRAM /////////
  psum_error = 0;
  if (psum_is_final)
    $display("############ psum.txt holds the %0d final outputs: per-kij psum check skipped ##############", len_onij);
  else if (n_gold != len_kij*len_nij) begin
    $display("############ psum.txt has %0d psums, expected %0d ##############", n_gold, len_kij*len_nij);
    psum_error = 1;
  end
  else begin
    for (i=0; i<len_kij*len_nij; i=i+1) begin
      if (core_instance.pmem_instance.memory[i] !== psum_gold[i]) begin
        psum_error = psum_error + 1;
        $display("psum SRAM[%0d] (kij %0d, nij %0d): got %h, expected %h", i, i/len_nij, i%len_nij, core_instance.pmem_instance.memory[i], psum_gold[i]);
      end
    end
    if (psum_error == 0) $display("############ psum Data matched: all %0d psums in the psum SRAM match psum.txt ##############", len_kij*len_nij);
    else                 $display("############ %0d psum errors in the psum SRAM ##############", psum_error);
  end
  //////////////////////////////////


  ////////// Accumulation /////////
  error = 0;



  $display("############ Verification Start during accumulation #############");

  for (i=0; i<len_onij+1; i=i+1) begin

    #0.5 clk = 1'b0;
    #0.5 clk = 1'b1;

    if (i>0) begin
     answer = exp_acc[i-1];
       if (psum_is_final) ;  // no expected accumulated output available
       else if (sfp_out == answer)
         $display("%2d-th accumulated output featuremap Data matched! :D", i);
       else begin
         $display("%2d-th accumulated output featuremap Data ERROR!!", i);
         $display("sfpout: %128b", sfp_out);
         $display("answer: %128b", answer);
         error = error + 1;
       end

     // store the accumulated output back to the psum SRAM
     #0.5 clk = 1'b0; CEN_pmem = 0; WEN_pmem = 0; sfp_wr = 1; A_pmem = acc_base + i-1;
     #0.5 clk = 1'b1;
     #0.5 clk = 1'b0; CEN_pmem = 1; WEN_pmem = 1; sfp_wr = 0; A_pmem = 0;
     #0.5 clk = 1'b1;
     #0.5 clk = 1'b0;
     #0.5 clk = 1'b1;
    end

    if (i<len_onij) begin
    #0.5 clk = 1'b0; reset = 1;
    #0.5 clk = 1'b1;
    #0.5 clk = 1'b0; reset = 0;
    #0.5 clk = 1'b1;

    for (j=0; j<len_kij+1; j=j+1) begin

      #0.5 clk = 1'b0;
        if (j<len_kij) begin CEN_pmem = 0; WEN_pmem = 1; A_pmem = acc_addr[i*len_kij+j]; end
                       else  begin CEN_pmem = 1; WEN_pmem = 1; end

        if (j>0)  acc = 1;
      #0.5 clk = 1'b1;
    end

    #0.5 clk = 1'b0; acc = 0;
    #0.5 clk = 1'b1;
    end
  end

  //////////////////////////////////


  ////////// ReLU /////////
  // read each accumulated output back from the psum SRAM, apply ReLU in the SFU, store it back
  $display("############ Verification Start during ReLU #############");
  relu = 1;

  for (i=0; i<len_onij; i=i+1) begin

    #0.5 clk = 1'b0; reset = 1;
    #0.5 clk = 1'b1;
    #0.5 clk = 1'b0; reset = 0;
    #0.5 clk = 1'b1;

    #0.5 clk = 1'b0; CEN_pmem = 0; WEN_pmem = 1; A_pmem = acc_base + i;
    #0.5 clk = 1'b1;
    #0.5 clk = 1'b0; CEN_pmem = 1; acc = 1;
    #0.5 clk = 1'b1;
    #0.5 clk = 1'b0; acc = 0;
    #0.5 clk = 1'b1;
    #0.5 clk = 1'b0;
    #0.5 clk = 1'b1;

    answer = exp_relu[i];
    if (sfp_out == answer)
      $display("%2d-th output featuremap Data matched! :D", i+1);
    else begin
      $display("%2d-th output featuremap Data ERROR!!", i+1);
      $display("sfpout: %128b", sfp_out);
      $display("answer: %128b", answer);
      error = error + 1;
    end

    #0.5 clk = 1'b0; CEN_pmem = 0; WEN_pmem = 0; sfp_wr = 1; A_pmem = relu_base + i;
    #0.5 clk = 1'b1;
    #0.5 clk = 1'b0; CEN_pmem = 1; WEN_pmem = 1; sfp_wr = 0; A_pmem = 0;
    #0.5 clk = 1'b1;
    #0.5 clk = 1'b0;
    #0.5 clk = 1'b1;
  end

  relu = 0;

  // final outputs stored in the psum SRAM
  for (i=0; i<len_onij; i=i+1) begin
    if (core_instance.pmem_instance.memory[relu_base+i] !== exp_relu[i]) begin
      $display("psum SRAM[%0d] does not hold the %0d-th ReLU output", relu_base+i, i+1);
      error = error + 1;
    end
  end
  //////////////////////////////////


  if (error == 0 && psum_error == 0) begin
  	$display("############ No error detected ##############");
  	$display("########### Project Completed !! ############");
  end
  else
  	$display("############ %0d errors detected ##############", error + psum_error);

  total_cycle = $time;
  $display("Total simulation time: %0d cycles", total_cycle);

  for (t=0; t<10; t=t+1) begin
    #0.5 clk = 1'b0;
    #0.5 clk = 1'b1;
  end

  #10 $finish;

end

always @ (posedge clk) begin
   inst_w_q   <= inst_w;
   D_xmem_q   <= D_xmem;
   CEN_xmem_q <= CEN_xmem;
   WEN_xmem_q <= WEN_xmem;
   A_pmem_q   <= A_pmem;
   CEN_pmem_q <= CEN_pmem;
   WEN_pmem_q <= WEN_pmem;
   A_xmem_q   <= A_xmem;
   ofifo_rd_q <= ofifo_rd;
   acc_q      <= acc;
   sfp_wr_q   <= sfp_wr;
   relu_q     <= relu;
   ififo_wr_q <= ififo_wr;
   ififo_rd_q <= ififo_rd;
   l0_rd_q    <= l0_rd;
   l0_wr_q    <= l0_wr ;
   execute_q  <= execute;
   load_q     <= load;
end


endmodule
