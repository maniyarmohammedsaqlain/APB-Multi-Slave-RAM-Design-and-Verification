module apb_ram_multi #(
  parameter NUM_SLAVES = 10,
  parameter DEPTH = 32
)(
  input  logic        presetn,
  input  logic        pclk,
  input  logic        psel0,
  input  logic        psel1,
  input  logic        psel2,
  input  logic        psel3,
  input  logic        psel4,
  input  logic        psel5,
  input  logic        psel6,
  input  logic        psel7,
  input  logic        psel8,
  input  logic        psel9,

  input  logic        penable,
  input  logic        pwrite,
  input  logic [31:0] paddr,
  input  logic [31:0] pwdata,
  output logic [31:0] prdata,
  output logic        pready,
  output logic        pslverr
);

 
  logic [31:0] mem [NUM_SLAVES-1:0][DEPTH-1:0];

  typedef enum {IDLE, SETUP, ACCESS, TRANSFER} state_t;
  state_t state;

  
  int sel_idx;

  always@(posedge pclk) begin
    if (!presetn) begin
      state   = IDLE;
      prdata  = 32'h0;
      pready  = 1'b0;
      pslverr = 1'b0;

      for (int s = 0; s < NUM_SLAVES; s++) begin
        for (int i = 0; i < DEPTH; i++) begin
          mem[s][i] = '0;
        end
      end
    end
    else begin
      case(state)
        IDLE: begin
          pready  = 1'b0;
          pslverr = 1'b0;
          state   = SETUP;
        end

        SETUP: begin
          sel_idx = -1;
          if (psel0) sel_idx = 0;
          else if (psel1) sel_idx = 1;
          else if (psel2) sel_idx = 2;
          else if (psel3) sel_idx = 3;
          else if (psel4) sel_idx = 4;
          else if (psel5) sel_idx = 5;
          else if (psel6) sel_idx = 6;
          else if (psel7) sel_idx = 7;
          else if (psel8) sel_idx = 8;
          else if (psel9) sel_idx = 9;

          if (sel_idx != -1) state <= ACCESS;
          else state = SETUP;
        end

        ACCESS: begin
          if (sel_idx != -1) begin
            if (pwrite && penable) begin
              if (paddr < DEPTH) begin
                mem[sel_idx][paddr] <= pwdata;
                prdata  = 32'h0;
                pslverr = 1'b0;
              end else begin
                pslverr = 1'b1;
              end
              pready = 1'b1;
              state  = TRANSFER;
            end
            else if (!pwrite && penable) begin
              if (paddr < DEPTH) begin
                prdata  = mem[sel_idx][paddr];
                pslverr = 1'b0;
              end else begin
                prdata  = 32'hxxxxxxxx;
                pslverr = 1'b1;
              end
              pready = 1'b1;
              state  = TRANSFER;
            end
          end else begin
            pslverr = 1'b1;
            pready  = 1'b1;
            state   = TRANSFER;
          end
        end

        TRANSFER: begin
          pready  = 1'b0;
          pslverr = 1'b0;
          state   = SETUP;
        end

      endcase
    end
  end

endmodule

interface apb_if ();
  logic        pclk;
  logic        presetn;
  logic [31:0] paddr;
  logic        pwrite;
  logic [31:0] pwdata;
  logic        penable;
  

  logic psel0;
  logic psel1;
  logic psel2;
  logic psel3;
  logic psel4;
  logic psel5;
  logic psel6;
  logic psel7;
  logic psel8;
  logic psel9;


  logic [31:0] prdata;
  logic        pslverr;
  logic        pready;
endinterface
