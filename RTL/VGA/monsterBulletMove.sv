// (c) Technion IIT, Department of Electrical Engineering 2025 
//-- Alex Grinshpun Apr 2017
//-- Dudy Nov 13 2017
// SystemVerilog version Alex Grinshpun May 2018
// coding convention dudy December 2018
// updated Eyal Lev April 2023
// updated to state machine Dudy March 2023 
// update the hit and collision algoritm - Eyal MAR 2024   
// good practice code - Dudy MAR 2025  ert

module monsterBulletMove	(	
 
					input	 logic clk,
					input	 logic resetN,
					input	 logic startOfFrame,                    //short pulse every start of frame 30Hz 
					input  logic collision,                       //collision if bullet hits an monster
					input logic [10:0] Dout,
					input logic monsterAlive,
					input logic signed [10:0] monsterTLX,
					input logic signed [10:0] monsterTLY,
					output logic signed 	[10:0] topLeftX,          // output the top left corner 
					output logic signed	[10:0] topLeftY  // can be negative , if the object is partliy outside 
					
);
 int 	 topLeftX_tmp; // output the top left corner 
 int   topLeftY_tmp;  // can be negative , if the object is partliy outside 

// a module used to generate the  ball trajectory.  

parameter int INITIAL_X = 280;
parameter int INITIAL_Y = 185;
parameter int INITIAL_X_SPEED = 40;
parameter int INITIAL_Y_SPEED = 20;
parameter int Y_ACCEL = -10;
parameter logic [3:0] SHOT_ID = 6;

//const int	FIXED_POINT_MULTIPLIER = 64; // note it must be 2^n 
const logic signed 	[10:0]	FIXED_POINT_MULTIPLIER = 64; // note it must be 2^n 
// FIXED_POINT_MULTIPLIER is used to enable working with integers in high resolution so that 
// we do all calculations with topLeftX_FixedPoint to get a resolution of 1/64 pixel in calcuatuions,
// we devide at the end by FIXED_POINT_MULTIPLIER which must be 2^n, to return to the initial proportions


// movement limits 
const int   OBJECT_WIDTH_X = 8;
const int   OBJECT_HIGHT_Y = 16;
const int	SafetyMargin   =	2;

const int	x_FRAME_LEFT	=	(SafetyMargin)* FIXED_POINT_MULTIPLIER; 
const int	x_FRAME_RIGHT	=	(639 - SafetyMargin - OBJECT_WIDTH_X)* FIXED_POINT_MULTIPLIER; 
const int	y_FRAME_TOP		=	(SafetyMargin) * FIXED_POINT_MULTIPLIER;
const int	y_FRAME_BOTTOM	=	480 * FIXED_POINT_MULTIPLIER; //- OBJECT_HIGHT_Y

enum  logic [2:0] {IDLE_ST,         	// initial state
						 MOVE_ST, 				// moving no colision 
						 START_OF_FRAME_ST, 	          // startOfFrame activity-after all data collected 
						 POSITION_CHANGE_ST, // position interpolate 
						 POSITION_LIMITS_ST  // check if inside the frame  
						}  SM_Motion ;

int Xspeed  ; // speed    
int Yspeed  ; 
int Xposition ; //position   
int Yposition ;  

logic fireAvailable ;       //knowing if the bullet is availavle

logic [3:0] shotType;       //if the monster can shoot
logic [2:0] monsterRow;     
logic [3:0] monsterColumn;

int monsterOffsetX;
int monsterOffsetY;

assign monsterOffsetX = monsterColumn*32 + 12; //a formula to calc the start position	
assign monsterOffsetY = monsterRow*32 + 32;    //related to monster position

assign shotType      = Dout[10:7];
assign monsterRow    = Dout[6:4];
assign monsterColumn = Dout[3:0];



 


 //---------
 
always_ff @(posedge clk or negedge resetN)
begin : fsm_sync_proc

	if (resetN == 1'b0) begin 
		SM_Motion <= IDLE_ST ; 
		Xspeed <= 0   ; 
		Yspeed <= 0  ; 
//		Xposition <= 0  ; 
//		Yposition <= 0   ; 
		Xposition <= INITIAL_X*FIXED_POINT_MULTIPLIER ; 
		Yposition <= y_FRAME_BOTTOM;
		fireAvailable <= 1;
	
	end 	
	
	else begin
	
		
		case(SM_Motion)
		
		//------------
			IDLE_ST: begin
		//------------
		
				Xspeed  <= INITIAL_X_SPEED ; 
				Yspeed  <= INITIAL_Y_SPEED  ; 
				Xposition <= INITIAL_X*FIXED_POINT_MULTIPLIER; 
				Yposition <= y_FRAME_BOTTOM; //out of the box

				if (startOfFrame) 
					SM_Motion <= MOVE_ST ;
 	
			end
	
		//------------
			MOVE_ST:  begin     // moving collecting colisions 
		//------------
		// keys direction change 
		
				if (Yposition > y_FRAME_BOTTOM || (collision && !fireAvailable)) begin //can the monster fire?

					fireAvailable <= 1'b1;                                 //the monster can fire
					Yposition <= y_FRAME_BOTTOM; 									 //the bullet has a positive limit position

				end
				else if ((shotType==SHOT_ID) && fireAvailable && monsterAlive) begin

					fireAvailable <= 1'b0;  

					Xposition <= (monsterTLX + monsterOffsetX) * FIXED_POINT_MULTIPLIER; 
																													

					Yposition <= (monsterTLY + monsterOffsetY)* FIXED_POINT_MULTIPLIER;

				end  
				
				
				
				if (startOfFrame )
					SM_Motion <= START_OF_FRAME_ST ; 
					
					
				
		end 
		
		//------------
			START_OF_FRAME_ST:  begin      //check if any colisin was detected 
		//------------
			Xspeed <= 0 ;
			Yspeed <= INITIAL_Y_SPEED ;					
			SM_Motion <= POSITION_CHANGE_ST ; 
			Xposition <= Xposition;	  
			Yposition <= Yposition;	
		end 

		//------------------------
			POSITION_CHANGE_ST : begin  // position interpolate 
		//------------------------
	
				if (fireAvailable) begin //if the player can fire and he wants to so generate a bullet

					Xposition <= Xposition;	  
					Yposition <= Yposition;	  

				end
				else if (!fireAvailable) begin

					Xposition <= Xposition + Xspeed;
					Yposition <= Yposition + Yspeed;

				end
				
				// accelerate 
			
				//if (Yspeed < MAX_Y_SPEED ) //  limit the speed while going down 
   			//	Yspeed <= Yspeed - Y_ACCEL ; // deAccelerate : slow the speed down every clock tick 
	
				
				SM_Motion <= POSITION_LIMITS_ST ; 
			end
		
		//------------------------
			POSITION_LIMITS_ST : begin  //check if still inside the frame 
		//------------------------
		if (Xposition < x_FRAME_LEFT) 
						Xposition <= x_FRAME_LEFT ; 
		if (Xposition > x_FRAME_RIGHT)                               
						Xposition <= x_FRAME_RIGHT ;                     
		if (Yposition < y_FRAME_TOP) 
						Yposition <= y_FRAME_TOP ; 

				SM_Motion <= MOVE_ST ; 
			
			end
		
		endcase  // case 

		
	end 

end // end fsm_sync


//return from FIXED point trunc back to prame size parameters 
  
assign 	topLeftX_tmp = Xposition / FIXED_POINT_MULTIPLIER ;   // note it must be 2^n 
assign 	topLeftY_tmp = Yposition / FIXED_POINT_MULTIPLIER ;    

assign 	topLeftX = {topLeftX_tmp[10:0]} ;   // note it must be 2^n 
assign 	topLeftY = {topLeftY_tmp[10:0]} ;    	

endmodule	
//---------------
 
