function folder = fetchData(folder, archive)
%FETCHDATA Install only the four verified inputs from the authors' archive.
%   FOLDER = employment.fetchData() downloads the public replication ZIP and
%   creates data/ in the working directory. Supply an optional destination
%   and a local ZIP for offline use. Existing inputs are checked and reused.
%   Requires the MATLAB JVM. No downloaded MATLAB file is extracted or run.
%
%   Example
%       employment.fetchData("data", "replication.zip")
%
%   See also employment.readData, run_study

    arguments
        folder (1,1) string = "data"
        archive (1,1) string = ""
    end

    files = manifest();
    paths = fullfile(folder, files.Name);
    if all(isfile(paths))
        verifyFiles(paths, files)
        return
    elseif any(isfile(paths))
        error("employment:PartialData", ...
            "Incomplete data in %s. Choose a new folder or supply all four files.", folder)
    end

    staging = string(tempname);
    mkdir(staging)
    cleanup = onCleanup(@() rmdir(staging, "s"));
    if archive == ""
        url = "https://www.dropbox.com/sh/mmvsr5180zkxrnn/AADLShYnHdxz0Y79v6O1naWta?dl=1";
        archive = fullfile(staging, "archive.zip");
        websave(archive, url, weboptions(Timeout=90, ContentType="binary"));
    end

    % Read a fixed allowlist. Archive paths never become output paths.
    extractInputs(archive, staging, files)
    staged = fullfile(staging, files.Name);
    verifyFiles(staged, files)
    if ~isfolder(folder)
        mkdir(folder)
    end
    for i = 1:height(files)
        if isfile(paths(i))
            error("employment:ExistingData", "Refusing to overwrite %s.", paths(i))
        end
        copyfile(staged(i), paths(i))
    end
end

function files = manifest()
%MANIFEST Identify each published input by its exact byte count and SHA-256.

    Name = ["Employment_growth.xlsx"; "Google_trends.csv"; ...
        "MacroandSurvey.xlsx"; "Alternative_target_variables.xlsx"];
    Bytes = [13755; 171462; 255943; 277469];
    Digest = [
        "ec0bab771cf4c1a98a6454db567a0c9d474d53011fdb10da397e720f3574896f"
        "200eed834c02dcc9741fb0678b55a49f8f30ae316dc82c2aabc7526936b89263"
        "d38b0806f01a1c325992529d043426f24779065accc09400450fcfb3dc48f2bb"
        "4090d889e1c563f26a1ed2e0771452d7a2491388d6112486d3ce75abe2538911"
    ];
    files = table(Name, Bytes, Digest);
end

function extractInputs(archive, staging, files)
%EXTRACTINPUTS Stream the four expected ZIP entries into a temporary directory.

    zip = java.util.zip.ZipFile(char(archive));
    closeZip = onCleanup(@() zip.close());
    for i = 1:height(files)
        entry = zip.getEntry(char("Data/" + files.Name(i)));
        if isempty(entry) || entry.getSize() ~= files.Bytes(i)
            error("employment:Archive", "Missing or unexpected entry for %s.", files.Name(i))
        end
        stream = zip.getInputStream(entry);
        out = java.io.File(char(fullfile(staging, files.Name(i))));
        java.nio.file.Files.copy(stream, out.toPath(), javaArray("java.nio.file.CopyOption", 0));
        stream.close()
    end
end

function verifyFiles(paths, files)
%VERIFYFILES Reject modified inputs before copying anything to the destination.

    sha = java.security.MessageDigest.getInstance("SHA-256");
    for i = 1:height(files)
        file = java.io.File(char(paths(i)));
        bytes = java.nio.file.Files.readAllBytes(file.toPath());
        digest = typecast(sha.digest(bytes), "uint8");
        hex = lower(string(reshape(dec2hex(digest, 2).', 1, [])));
        if hex ~= files.Digest(i)
            error("employment:Checksum", "SHA-256 mismatch for %s.", files.Name(i))
        end
    end
end
