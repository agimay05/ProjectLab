
// game controller dudy Febriary 2020
// (c) Technion IIT, Department of Electrical Engineering 2021 
//updated --Eyal Lev 2021


module	game_controller	(	
			input	logic	clk,
			input	logic	resetN,
			input	logic	startOfFrame,  // short pulse every start of frame 30Hz 
			input	logic	drawing_request_smiley,
			input	logic	drawing_request_boarders,
			input logic bulletDR,
			input	logic	boxDrawingRequest,
			input	logic	monsterDR,
			input logic plasma1DR,
			input logic plasma2DR,
			input logic plasma3DR,
			input logic plasma4DR,

			output logic collision,
			output logic SingleHitPulse,
			output logic collision_Smiley_Hart,
			output logic collPlayerPlasma1,
			output logic collPlayerPlasma2,
			output logic collPlayerPlasma3,
			output logic collPlayerPlasma4
			
);

logic flag ; // a semaphore to set the output only once per frame regardless of number of collisions 
logic collision_smiley_number; // collision between Smiley and number - is not output

assign collision =  bulletDR && monsterDR; 
assign collPlayerPlasma1 = plasma1DR && drawing_request_smiley;
assign collPlayerPlasma2 = plasma2DR && drawing_request_smiley;
assign collPlayerPlasma3 = plasma3DR && drawing_request_smiley;
assign collPlayerPlasma4 = plasma4DR && drawing_request_smiley;

always_ff@(posedge clk or negedge resetN)
begin
	if(!resetN)
	begin 
		flag	<= 1'b0;
		SingleHitPulse <= 1'b0 ; 
		
	end 
	else begin 
	
			SingleHitPulse <= 1'b0 ; // default 
			if(startOfFrame) 
				flag <= 1'b0 ; // reset for next time 
				
//	----#7 - change the collision condition below to _smiley_number ---------

if ( collision_smiley_number  && (flag == 1'b0)) begin 
			flag	<= 1'b1; // to enter only once 
			SingleHitPulse <= 1'b1 ; 
		end ; 
 
	end 
end

endmodule
