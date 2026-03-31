%% 단일 시뮬레이션 및 궤적
load_system('no04_geoplotWithTargetOnTheMap.slx');
simResults = sim('no04_geoplotWithTargetOnTheMap.slx');

TFinal          = simResults.tout(end);
XeFinal          = simResults.yout{1}.Values.Data(end,1);
YeFinal          = simResults.yout{1}.Values.Data(end,2);
UeFinal          = simResults.yout{2}.Values.Data(end,1);
VeFinal          = simResults.yout{2}.Values.Data(end,2);
WeFinal          = simResults.yout{2}.Values.Data(end,3);
figure;
plot3(simResults.yout{1}.Values.Data(:,1),simResults.yout{1}.Values.Data(:,2),...
      simResults.yout{1}.Values.Data(:,3));
zlim([0 max(simResults.yout{1}.Values.Data(:,3))]);
grid on;
xlabel('Xe (m)');
ylabel('Ye (m)');
zlabel('Ze (m)');

%% 위성사진 기준
% (34.447592, 127.534797) -  나로우주센터 (전남 고흥)
% (35.176250, 128.944814) -  김해공항
latInitial = 35.176250;
longInitial = 128.944814;
headingInitial = 0;
figure;
llaPosition = flat2lla([simResults.yout{1}.Values.Data(:,1) ...
                        simResults.yout{1}.Values.Data(:,2) ...
                     -1*simResults.yout{1}.Values.Data(:,3)],...
                     [latInitial, longInitial], headingInitial,0);
geoplot(llaPosition(:,1), llaPosition(:,2),'r','LineWidth',2)
geolimits([min(llaPosition(:,1))-0.01 max(llaPosition(:,1))+0.01],...
          [min(llaPosition(:,2))-0.01 max(llaPosition(:,2))+0.01])
geobasemap satellite

%% 몬테카를로 병렬 시뮬레이션

numSim             = 100;
windDisturbance    = true;
gustStartTime      = randi(100,[1 numSim]);     

% 사출 고도 및 낙하산 적용 시점의 편차

ZeDeviation        = 5;    
hOpeningDeviation  = 5;    

airdropAltitude = ZeDeviation.*randn(numSim,1) + ZeInitial;
openingAltitude = hOpeningDeviation.*randn(numSim,1) + hOpening;
%% 

in(1:numSim) = Simulink.SimulationInput('no04_geoplotWithTargetOnTheMap');
for simNumber = 1:1:numSim
    in(simNumber) = in(simNumber).setVariable('hOpening',openingAltitude(simNumber));
    in(simNumber) = in(simNumber).setVariable('Ze',airdropAltitude(simNumber));
    in(simNumber) = in(simNumber).setVariable('windSeed',gustStartTime(simNumber));
end
simResults = parsim(in, 'UseFastRestart','on','ShowSimulationManager', 'on',...
                    'ShowProgress','on','TransferBaseWorkspaceVariables','on');
%% 
% The results of the multiple simulations are plotted below. From the plot, 
% it is seen that the input uncertainties result in a small deviation of the landing 
% site of the parachute. 

figure;
for simNumber = 1:1:numSim
    plot3(simResults(1,simNumber).yout{1}.Values.Data(:,1),...
          simResults(1,simNumber).yout{1}.Values.Data(:,2),...
          simResults(1,simNumber).yout{1}.Values.Data(:,3));
    hold on;
end
grid on;
title(["Monte Carlo Simulation Results for Variations in the";...
       "Wind Disturbance, Airdrop and Opening Altitudes"]);
xlabel('Xe (m)');
ylabel('Ye (m)');
zlabel('Ze (m)');
%% 
% The simulation results are also represented as a geoplot in the satellite 
% view. 

figure;
gx = geoaxes;
for simNumber = 1:1:numSim
    llaPosition = flat2lla([simResults(1,simNumber).yout{1}.Values.Data(:,1) ...
                            simResults(1,simNumber).yout{1}.Values.Data(:,2) ...
                           -1*simResults(1,simNumber).yout{1}.Values.Data(:,3)],...
                           [latInitial, longInitial], headingInitial,0);
    geoplot(gx,llaPosition(:,1), llaPosition(:,2),'LineWidth',2)
    geolimits(gx,[min(llaPosition(:,1,:))-0.01 max(llaPosition(:,1,:))+0.01],...
                 [min(llaPosition(:,2,:))-0.01 max(llaPosition(:,2,:))+0.01])
    geobasemap(gx,"satellite")
    hold on
end
%% 
% The plot is zoomed in to reflect the differences in the landing sites
% corresponding to each of the parachute simulations.

figure;
gx = geoaxes;
for simNumber = 1:1:numSim
    llaPosition = flat2lla([simResults(1,simNumber).yout{1}.Values.Data(:,1) ...
                            simResults(1,simNumber).yout{1}.Values.Data(:,2) ...
                         -1*simResults(1,simNumber).yout{1}.Values.Data(:,3)],...
                           [latInitial, longInitial], headingInitial,0);
    geoplot(gx,llaPosition(:,1), llaPosition(:,2),'LineWidth',2)
    geolimits(gx,[35.1756, 35.1790],[128.9411, 128.9498]) % 김해공항
    geobasemap(gx,"satellite")
    hold on
end
%% 
% The example demonstrates Monte Carlo analysis for parachute simulation with 
% variations in the wind disturbance, airdrop and opening altitudes. Observe the 
% simulation results of Monte Carlo analysis by varying the start time of the 
% wind gust and standard deviations of the airdrop and opening altitudes.
% Delete Current Pool
% Use the parallel pool object to delete the current pool of parallel workers 
% created by |parsim|.

delete(gcp('nocreate'));