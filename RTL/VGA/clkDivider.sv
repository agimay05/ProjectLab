module	clkDivider	(	
					input	logic	clk,
					input	logic	resetN,
					output logic clk2
 ) ;
 

logic [25:0] counter;

parameter int limit = 1574999; //1574999 is for 10Hz clk

always_ff@(posedge clk or negedge resetN)
begin
	if(!resetN) begin
		counter <= 0 ;
		clk2 <=0 ;
	end
	else begin
		
		if (counter == limit) begin
            counter <= 0;
            clk2 <= ~clk2;
      end
		else begin
				counter <= counter + 1 ;
		end
	end 
end
   
endmodule

