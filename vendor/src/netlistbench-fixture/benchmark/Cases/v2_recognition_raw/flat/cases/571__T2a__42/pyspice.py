from PySpice.Spice.Netlist import Circuit

circuit = Circuit('571')

circuit.R('0', 'vdd', 'vout1', '2.7k')
circuit.R('1', 'vdd', 'vout2', '470')
circuit.M('5', 'vout1', 'vout2', 'net40', 'vss', 'nmos', l='1u', w='480n')
circuit.M('4', 'vout2', 'vout1', 'net40', 'vss', 'nmos', l='360n', w='5.76u')
circuit.M('3', 'vout2', 'vout2', 'net43', 'vss', 'nmos', l='360n', w='3.84u')
circuit.M('2', 'vout1', 'vout1', 'net43', 'vss', 'nmos', l='1u', w='360n')
circuit.M('1', 'vout1', 'vin2', 'vss', 'vss', 'nmos', l='500n', w='480n')
circuit.M('0', 'net40', 'vin1', 'vss', 'vss', 'nmos', l='360n', w='5.76u')

