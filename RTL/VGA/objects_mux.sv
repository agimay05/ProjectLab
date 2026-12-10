
// (c) Technion IIT, Department of Electrical Engineering 2025 
//-- Alex Grinshpun Apr 2017
//-- Dudy Nov 13 2017
// SystemVerilog version Alex Grinshpun May 2018
// coding convention dudy December 2018

//-- Eyal Lev 31 Jan 2021

module	objects_mux	(	
//		--------	Clock Input	 	
					input		logic	clk,
					input		logic	resetN,
					input		logic	smileyDrawingRequest,
					input		logic	[7:0] smileyRGB, 
					input		logic	boxDrawingRequest, 
					input		logic	[7:0] boxRGB, 
					input    logic monsterDR, 
					input		logic	[7:0] monsterRGB,   
					input		logic	[7:0] backGroundRGB, 
					input		logic	BGDrawingRequest, 
					input		logic	[7:0] RGB_MIF, 
					input    logic bulletDR,
					input    logic [7:0] bulletRGB,
					input		logic	plasma1DR,
					input		logic	[7:0] plasma1RGB, 
					input		logic	plasma2DR,
					input		logic	[7:0] plasma2RGB, 
					input		logic	plasma3DR,
					input		logic	[7:0] plasma3RGB, 
					input		logic	plasma4DR,
					input		logic	[7:0] plasma4RGB, 
					
				   output	logic	[7:0] RGBOut
);

always_ff@(posedge clk or negedge resetN)
begin
	if(!resetN) begin
			RGBOut	<= 8'b0;
	end
	
	else begin
		if (smileyDrawingRequest == 1'b1 )   
			RGBOut <= smileyRGB;  //first priority 
		 
//--- add logic for box here ------------------------------------------------------		
		
		else if(boxDrawingRequest == 1'b1 )
			RGBOut <= boxRGB; //second priority 
				
//---------------------------------------------------------------------------------		
 		
		else if (bulletDR == 1'b1)
				RGBOut <= bulletRGB;
				
		else if(plasma1DR == 1'b1)
				RGBOut <= plasma1RGB;
				
		else if(plasma2DR == 1'b1)
				RGBOut <= plasma2RGB;
				
		else if(plasma3DR == 1'b1)
				RGBOut <= plasma3RGB;
				
		else if(plasma4DR == 1'b1)
				RGBOut <= plasma4RGB;
				
		else if (monsterDR == 1'b1)
				RGBOut <= monsterRGB;
		else if (BGDrawingRequest == 1'b1)
				RGBOut <= backGroundRGB ;
		else RGBOut <= RGB_MIF ;// last priority 
		end ; 
	end

endmodule


