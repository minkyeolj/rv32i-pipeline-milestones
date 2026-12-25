// Milestone 4: selected implementation changes from RV32I_CPU/basic_modules.v.
// Extracts in source order; these are not standalone Verilog modules.
// Original course framework credited in README.md.

// Original file lines 232-234
	  // ##### minkyeol jang: Start #####
	  4'b0100: result <= #`simdelay (a << b[4:0]); // slli
	  // ##### minkyeol jang: End #####
