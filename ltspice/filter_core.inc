* Unity-gain Sallen-Key network. The stepped RSET applies to both resistors.
* The TL072 model takes IN+, IN-, V+, V-, and OUT in that order.
.include tl072.lib
Vpos vcc 0 9
Vneg vee 0 -9
R1 in junction {RSET}
R2 junction plus {RSET}
C1a junction filter_out 10n
C1b junction filter_out 3.9n
C2a plus 0 4.7n
C2b plus 0 2.2n
XU1 plus filter_out vcc vee filter_out TL072
Riso filter_out out 100
Rload out 0 100k
