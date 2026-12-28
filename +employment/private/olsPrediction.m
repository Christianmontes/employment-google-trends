function value = olsPrediction(x, y, next)
%OLSPREDICTION Fit OLS with a constant and predict a single row.
%   A repeated bootstrap sample can make columns dependent. Use the
%   minimum-norm solution in that case, without changing warning settings.

    if isempty(x)
        value = mean(y);
        return
    end
    design = [ones(size(x, 1), 1), x];
    [q, r] = qr(design, "econ");
    if size(r, 1) < size(r, 2) || rcond(r) < eps * size(design, 1)
        coefficients = lsqminnorm(design, y);
    else
        coefficients = r \ (q' * y);
    end
    value = [1, next] * coefficients;
end
