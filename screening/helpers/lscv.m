function h = lscv(x)
% one sided LSCV bandwidth selection for Gaussian kernel density estimation

x = x(:);
n = length(x);

pd = x - x';

hmax = 1.144*std(x)*n^(-1/5);
hmin = 0.1*hmax;

hgrid = linspace(hmin, hmax, 300);
cv = zeros(size(hgrid));

for j = 1:length(hgrid)
    h1 = hgrid(j);
    term1 = sum(exp(-pd(:).^2/(4*h1^2)))/(2*sqrt(pi)*n^2*h1);
    E = exp(-pd.^2/(2*h1^2));
    E(1:n+1:end) = 0;

    term2 = sum(E(:))/(sqrt(2*pi)*n*(n-1)*h1);

    cv(j) = term1 - 2*term2;
end

[~,idx] = min(cv);
h = hgrid(idx);


