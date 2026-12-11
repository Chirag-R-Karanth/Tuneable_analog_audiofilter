function settings = filter_settings()
%FILTER_SETTINGS Nominal values for the unity-gain Sallen-Key filter.
% C1 connects the R1/R2 junction to the output. C2 connects the
% noninverting op-amp input to ground.

    settings.labelsHz = [350, 1000, 3000];
    settings.resistanceOhm = [47e3, 16e3, 5.36e3];
    settings.c1PartsFarad = [10, 3.9]*1e-9;
    settings.c2PartsFarad = [4.7, 2.2]*1e-9;
    settings.c1Farad = sum(settings.c1PartsFarad);
    settings.c2Farad = sum(settings.c2PartsFarad);
    settings.resistorTolerance = 0.01;
    settings.capacitorTolerance = 0.05;
end
