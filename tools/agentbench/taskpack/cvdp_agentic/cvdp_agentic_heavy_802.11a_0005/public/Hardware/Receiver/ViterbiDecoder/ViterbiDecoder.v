module ViterbiDecoder(Input, Reset, Clock, Output);
/*
 * Module `ViterbiDecoder`
 *
 * As Document issued decoding the received sequence by the Viterbi algorithm is recommended.
 * 
 * parameters:
 * Input    [1]: Input data stream
 * Reset    [1]: Active high asynchronous reset
 * Clock    [1]: Input clock
 * Output   [1]: Output descrambled data stream
 *
 *************************************************
 * @author : sadrasabouri(sabouri.sadra@gmail.com)
 *************************************************
 */
    input wire Input;
    input wire Reset; 
    input wire Clock;

    output reg Output;


    //  Pre-Defines:
    parameter MAX_LENGTH = 16;         //  len({Signal, Data}) / BPSK
    reg [7:0] CostsTilNow [0:63];       //  Cost of each state till now. 
    reg [0:7*MAX_LENGTH-1] Path [0:63]; //  Paths wich used for traceback


    reg inBuff;
    reg [9:0] counter;
    //  Input buffer handler:
    //      Buffer would be = {inBuff, Input} for more efficiency
    always @(posedge Clock, posedge Reset)
    begin
        if (Reset)
            inBuff <= 1'b0;
        else
            inBuff <= Input;
    end

    //  Viterbi FSM - Values:
    reg [1:0] CURRENT_SATE;
    //  0. BPMC (Branch and Path Metric Calculation):
    //      In this section branch metrics are calculated for each
    parameter BPMC = 0;
    reg collect_buffer;
    //  1. FIND_MIN (Find Minimum Value of Paths)
    parameter FIND_MIN = 1;
    reg [0:7] min_dist;
    reg [5:0] INDEX_MIN;
    //  2. TRCBCK (Trace Back Stage)
    parameter TRCBCK = 2;
    reg [0:MAX_LENGTH] output_buffer;
    //  3.  OUT_STATE (Stage in which output is shown bit by bit)
    parameter OUT_STATE = 3;

    //  Viterbit -state Graph
    integer i;
    always @(posedge Clock, posedge Reset)
    begin
        if (Reset)
        begin
            CURRENT_SATE <= BPMC;
            counter <= 10'b00_0000_0000;
        end
        else
        begin
            case (CURRENT_SATE)
                BPMC:
                begin
                    if (collect_buffer)
                    begin
                        if (counter == 10'b00_0000_0000)  //  First State
                        begin
                            counter <= counter + 10'b00_0000_0001;
                        end
                        else
                        begin
                            CURRENT_SATE <= FIND_MIN;
                            counter <= 0;
                        end
                    end
                end
                FIND_MIN:   // Find Minimum Value of Paths
                begin
                    if (counter < 64)
                    begin
                        counter <= counter + 10'b00_0000_0001;
                    end
                    else
                    begin
                        CURRENT_SATE <= BPMC;
                        counter <= 10'b00_0000_0000;
                    end
                end
                TRCBCK:
                begin
                    if (counter < MAX_LENGTH)
                    begin
                        counter <= counter + 10'b00_0000_0001;
                    end
                end
                OUT_STATE:
                begin
                    if (counter < MAX_LENGTH)
                    begin
                        counter <= counter + 10'b00_0000_0001;
                    end
                    else
                    begin
                        CURRENT_SATE <= BPMC;
                        counter <= 10'b00_0000_0000;
                    end
                end
                default: 
                begin
                    CURRENT_SATE <= BPMC;
                    counter <= 10'b00_0000_0000;
                end
            endcase
        end
    end

    // output assignement always block
    always @(posedge Clock, posedge Reset)
    begin
        if (Reset)
        begin
            inBuff <= 2'b00;
            collect_buffer <= 1'b0;
            for(i = 0; i < 64; i = i + 1)               //  Costs and Path Initilizing
            begin
                CostsTilNow[i] <= 8'hff;
                Path[i] <= {MAX_LENGTH{7'b1000000}};    //  Unknow state    
            end
            min_dist <= 8'haa;                          //  Maximum bit error
            INDEX_MIN <= 6'b000000;
            output_buffer <= 0;
             Output <= 1'b1;
        end
        else
        begin
            case (CURRENT_SATE)
                BPMC:
                begin
                    if (collect_buffer)
                    begin
                        if (counter == 10'b00_0000_0000)  //  First State
                        begin
                            //  State 0 -> 0  | Output : 00
                            Path[6'b000000] <= {7'b0000000, Path[6'b000000][7:MAX_LENGTH-1]};
                            CostsTilNow[6'b000000] <= $unsigned((inBuff ^ 1'b0) + (Input ^ 1'b0)); 

                        end
                        else if (counter < MAX_LENGTH)
                        begin
                            for(i = 0; i < 64; i = i + 1)   //  Costs and Path Initilizing
                            begin
                                //  If there exits a path to i <just> from {i[4:0], 0}
                                if      (Path[{i[4:0], 1'b0}][(counter-1)*7 +: 7] != 7'b1000000)
                                begin
                                    //                               Known, frome state 
                                    Path[i][counter*7 +: 7] <= {1'b0, i[4:0], 1'b0};
                                    
                                    //  Hamming Distance Calculation:
                                    //                  Cost till now                             XOR(In(0), O(0)=(x1+x3+x4+x6+x7))   +      XOR(In(1), O(1)=(x1+x2+x3+x4+x7))
                                    CostsTilNow[i] <= CostsTilNow[{i[4:0], 1'b0}] + $unsigned({1'b0, ^{inBuff, i[5], i[3], i[2], i[0], 1'b0}} + {1'b0, ^{Input, i[5], i[4], i[3], i[2], 1'b0}});
                                    
                                end
                                //  If there exits a path to i <just> from {i[4:0], 1}
                                else if (Path[{i[4:0], 1'b0}][(counter-1)*7 +: 7] == 7'b1000000 &&
                                         Path[{i[4:0], 1'b1}][(counter-1)*7 +: 7] != 7'b1000000)
                                begin
                                    //                               Known, frome state 
                                    Path[i][counter*7 +: 7] <= {1'b0, i[4:0], 1'b1};
                                    
                                    //  Hamming Distance Calculation:
                                    //                  Cost till now                             XOR(In(0), O(0)=(x1+x3+x4+x6+x7))   +      XOR(In(1), O(1)=(x1+x2+x3+x4+x7))
                                    CostsTilNow[i] <= CostsTilNow[{i[4:0], 1'b1}] + $unsigned({1'b0, ^{inBuff, i[5], i[3], i[2], i[0], 1'b1}} + {1'b0, ^{Input, i[5], i[4], i[3], i[2], 1'b1}});
                                    
                                end
                                else    //  State is unreachable
                                    CostsTilNow[i] <= 8'hff;
                            end
                        end
                    end
                end
                FIND_MIN:   // Find Minimum Value of Paths
                begin
                    if (counter < 64)
                    begin
                        if (CostsTilNow[counter] < min_dist)
                        begin
                            INDEX_MIN <= counter[5:0];
                        end
                    end
                end
                TRCBCK:
                begin
                    if (counter < MAX_LENGTH)
                    begin
                        INDEX_MIN <= Path[INDEX_MIN][(MAX_LENGTH - counter - 1)*7 + 1 +: 6];
                    end
                end
                OUT_STATE:
                begin
                    if (counter < MAX_LENGTH)
                    begin
                        Output <= output_buffer[counter];
                    end
                end
                default: 
                begin
                    inBuff <= 2'b00;
                    collect_buffer <= 1'b0;
                    for(i = 0; i < 64; i = i + 1)   //  Costs and Path Initilizing
                    begin
                        CostsTilNow[i] <= 8'b1111_1111;
                        Path[i] <= {MAX_LENGTH{7'b1000000}};    //  Unknow state
                    end
                    min_dist <= 8'haa;                          //  Maximum bit error
                    INDEX_MIN <= 6'b000000;
                    output_buffer <= 0;
                    Output <= 1'b1;
                end
            endcase
            collect_buffer <= ~collect_buffer;
        end
    end

endmodule
