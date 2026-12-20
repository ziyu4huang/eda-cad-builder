from PySpice.Spice.Netlist import Circuit

circuit = Circuit('220')

circuit.R('1', 'vout2', 'vdd', '4.7k')
circuit.R('0', 'vout1', 'vdd', '68k')
circuit.R('3', 'net09', 'net06', '15k')
circuit.R('2', 'net06', 'net07', '27k')
circuit.M('1', 'net06', 'vb1', 'vss', 'vss', 'nmos', l='250n', w='1.92u')
circuit.M('2', 'vout2', 'vin2', 'net09', 'vss', 'nmos', l='1u', w='1.92u')
circuit.M('0', 'vout1', 'vin1', 'net07', 'vss', 'nmos', l='1u', w='960n')

